---
name: untrusted-input-limits
description: Use when importing, downloading, extracting or parsing untrusted files, running external processes, or building local servers and webhook endpoints that need protection against resource exhaustion.
---
# Untrusted-input and service limits

Keep everything local by default. Reject input that exceeds a limit, clean up temporary output and show a plain error. Apply limits while reading, not only to declared metadata. The numbers below are starting defaults; let users lower or adjust them, while preserving safe defaults.

These measures limit abuse on the services you control. A distributed flood upstream of the device also needs protection from the hosting provider or network edge.

## 1. Archives

- Default to 200 MiB per archive, 200 MiB extracted in total, 100 MiB per file, 2,000 entries including directories, and at most 2 levels of nested archives. Count nested archives against one shared budget.
- Reject a compression ratio above 100:1. A small threshold, such as applying the ratio check only above 1 MiB, avoids rejecting tiny harmless files; absolute size limits still apply.
- Check declared sizes before extraction, then count actual streamed bytes. Check cumulative expansion too.
- Refuse absolute paths, drive letters, parent-directory segments, backslash ambiguity, duplicate or case-colliding paths, device files and hard links. Prefer refusing all symbolic links.
- Extract into a new private temporary directory. Reserve room for the full quota on disk and enforce filesystem quotas or an OS sandbox where available. Move the result to a new destination only after success; remove temporary output on failure.
- Never restore executable bits, ownership or special permissions from an untrusted archive. Refuse unsupported or encrypted formats rather than passing them to an unrestricted extractor.

```bash
python3 -B <this-skill-folder>/safe_extract.py <archive.zip> <new-output-folder>
```

The helper supports ZIP files with stored or deflated entries, including nested ZIPs. It refuses other compressed formats.

### Python: archive extraction

```python
# Import the adjacent helper. It checks ZIP metadata before reading entries,
# validates paths, streams 64 KiB chunks and removes partial output on failure.
from safe_extract import Limits, safe_extract

safe_extract(
    "import.zip",
    "new-output-folder",
    Limits(total_bytes=200 * 1024**2, file_bytes=100 * 1024**2,
           files=2000, depth=2, ratio=100),
)
```

### Node: archive extraction

Use a ZIP library that exposes entry metadata and streams. The following uses the permissively licensed `yauzl` library. Reject nested archives here or process them with one shared budget.

```js
import yauzl from "yauzl";
import fs from "node:fs";
import fsp from "node:fs/promises";
import os from "node:os";
import path from "node:path";
import { pipeline } from "node:stream/promises";
import { Transform } from "node:stream";

export async function extractZip(file, destination) {
  const MAX_TOTAL = 200 * 1024 * 1024;
  const MAX_FILE = 100 * 1024 * 1024;
  if ((await fsp.stat(file)).size > MAX_TOTAL) throw Error("Archive too large");
  const parent = path.dirname(path.resolve(destination));
  const temp = await fsp.mkdtemp(path.join(parent, ".extract-"));
  let zip, count = 0, total = 0, declared = 0;
  const seen = new Set();
  const deadline = Date.now() + 60000;
  let timer;

  try {
    zip = await new Promise((resolve, reject) =>
      yauzl.open(file, {
        lazyEntries: true, decodeStrings: true,
        strictFileNames: true, validateEntrySizes: true
      }, (err, z) => err ? reject(err) : resolve(z)));

    await new Promise((resolve, reject) => {
      const fail = err => { zip.close(); reject(err); };
      timer = setTimeout(() => fail(Error("Extraction timed out")), 60000);
      zip.on("error", fail);
      zip.on("end", resolve);
      zip.on("entry", async entry => {
        try {
          if (Date.now() > deadline) throw Error("Extraction timed out");
          if (++count > 2000) throw Error("Too many entries");
          const name = entry.fileName;
          const dir = name.endsWith("/");
          const parts = (dir ? name.slice(0, -1) : name).split("/");
          if (!name || name.length > 1024 || parts.length > 64 ||
              name.includes("\\") || /[\x00-\x1f:]/.test(name) ||
              parts.some(p => !p || p === "." || p === ".." || /[. ]$/.test(p)))
            throw Error("Unsafe path");
          const key = parts.join("/").normalize("NFC").toLowerCase();
          if (seen.has(key)) throw Error("Duplicate path");
          seen.add(key);

          const type = (entry.externalFileAttributes >>> 16) & 0o170000;
          if (type && type !== 0o100000 && type !== 0o040000)
            throw Error("Links and special files refused");
          if (entry.generalPurposeBitFlag & 1) throw Error("Encrypted entry");
          if (![0, 8].includes(entry.compressionMethod))
            throw Error("Unsupported compression");

          const size = entry.uncompressedSize;
          const packed = entry.compressedSize;
          declared += size;
          if (size > MAX_FILE || declared > MAX_TOTAL)
            throw Error("Declared size exceeds limit");
          if (size > 1024 * 1024 && (!packed || size / packed > 100))
            throw Error("Compression ratio exceeds limit");
          if (/\.(zip|gz|tgz|tar|bz2|xz|7z|rar|zst)$/i.test(name))
            throw Error("Nested archive refused");

          const target = path.resolve(temp, ...parts);
          if (!target.startsWith(temp + path.sep)) throw Error("Path escape");
          if (dir) {
            await fsp.mkdir(target, { recursive: true, mode: 0o700 });
          } else {
            await fsp.mkdir(path.dirname(target), { recursive: true, mode: 0o700 });
            const source = await new Promise((res, rej) =>
              zip.openReadStream(entry, (e, s) => e ? rej(e) : res(s)));
            let written = 0;
            const cap = new Transform({
              transform(chunk, encoding, done) {
                written += chunk.length;
                total += chunk.length;
                if (Date.now() > deadline || written > size ||
                    written > MAX_FILE || total > MAX_TOTAL ||
                    (written > 1024 * 1024 &&
                     (!packed || written / packed > 100)))
                  return done(Error("Extraction limit exceeded"));
                done(null, chunk);
              }
            });
            await pipeline(source, cap,
              fs.createWriteStream(target, { flags: "wx", mode: 0o600 }),
              { signal: AbortSignal.timeout(Math.max(1, deadline - Date.now())) });
            if (written !== size) throw Error("Size mismatch");
            const h = await fsp.open(target, "r");
            try {
              const magic = Buffer.alloc(4);
              await h.read(magic, 0, 4, 0);
              const hex = magic.toString("hex");
              if (hex.startsWith("504b") || hex.startsWith("1f8b") ||
                  hex === "fd377a58" || hex === "377abcaf" ||
                  hex === "52617221" || hex.startsWith("425a68") ||
                  hex === "28b52ffd")
                throw Error("Nested compressed file refused");
            } finally { await h.close(); }
          }
          zip.readEntry();
        } catch (err) { fail(err); }
      });
      zip.readEntry();
    });

    // Reserve a new destination exclusively; never overwrite existing work.
    const dest = path.resolve(destination);
    await fsp.mkdir(dest, { mode: 0o700 });
    try {
      for (const name of await fsp.readdir(temp))
        await fsp.rename(path.join(temp, name), path.join(dest, name));
    } catch (err) {
      await fsp.rm(dest, { recursive: true, force: true });
      throw err;
    }
  } finally {
    clearTimeout(timer);
    if (zip) zip.close();
    await fsp.rm(temp, { recursive: true, force: true });
  }
}
```

For a production Node service, also cap the ZIP central directory before opening the archive, as the Python helper does; a library can otherwise allocate memory for a huge directory first. Stop concurrent imports with a queue limit.

### Swift: archive extraction

Use this wrapper around the bundled Python helper when Python is available, or replace the worker with an in-process decoder that applies the same checks to every chunk. Do not launch the system `unzip` or `ditto` directly on untrusted archives.

```swift
import Foundation

enum InputError: Error {
    case rejected(String)
}

func extractZip(archive: URL, destination: URL, helper: URL,
                python: URL) throws {
    let attrs = try archive.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey])
    guard attrs.isRegularFile == true,
          let size = attrs.fileSize, size <= 200 * 1024 * 1024 else {
        throw InputError.rejected("Archive is missing or too large")
    }
    let p = Process()
    p.executableURL = python
    p.arguments = ["-B", helper.path, archive.path, destination.path,
                   "--max-mb", "200", "--max-files", "2000",
                   "--max-depth", "2", "--max-ratio", "100"]
    p.standardInput = FileHandle.nullDevice
    p.standardOutput = FileHandle.nullDevice
    p.standardError = FileHandle.nullDevice
    let done = DispatchSemaphore(value: 0)
    p.terminationHandler = { _ in done.signal() }
    try p.run()
    if done.wait(timeout: .now() + 65) == .timedOut {
        // Send SIGINT so Python can clean up its temporary directory.
        p.interrupt()
        if done.wait(timeout: .now() + 2) == .timedOut {
            p.terminate()
            if done.wait(timeout: .now() + 2) == .timedOut {
                kill(p.processIdentifier, SIGKILL)
            }
        }
        throw InputError.rejected("Extraction timed out")
    }
    guard p.terminationStatus == 0 else {
        throw InputError.rejected("Archive was rejected")
    }
}
```

For a self-contained sandboxed app, bundle a suitably licensed decoder or implement the decoder in a separate XPC service. If the OS forcibly kills a worker, remove the leftover staging directory at the next startup.

## 2. Downloads

- Allow HTTPS and approved hosts only. Block credentials embedded in URLs.
- Default to 50 MiB. Check `Content-Length`, then count bytes as they arrive, including when the header is absent or false.
- Use connection, idle and total deadlines. Limit redirects and recheck every redirect target. Do not forward authorisation headers to another host.
- Request uncompressed responses (`Accept-Encoding: identity`). If compressed content is accepted, enforce a second limit on decompressed bytes.
- When fetching a user-supplied URL from a server, prevent access to localhost, private networks and cloud metadata addresses, including through DNS changes and redirects, unless the user explicitly needs that local connection.
- Write to a private temporary file and delete it if anything fails.

### Python: download

```python
import os
import tempfile
import time
import urllib.request
from urllib.parse import urlsplit

def download(url, destination, allowed_hosts, limit=50 * 1024**2):
    def check(address):
        u = urlsplit(address)
        if (u.scheme != "https" or u.hostname not in allowed_hosts
                or u.username or u.password or u.port not in (None, 443)):
            raise ValueError("Download address refused")

    class Redirect(urllib.request.HTTPRedirectHandler):
        max_redirections = 3
        def redirect_request(self, req, fp, code, msg, headers, newurl):
            check(newurl)
            return super().redirect_request(req, fp, code, msg, headers, newurl)

    check(url)
    deadline = time.monotonic() + 60
    opener = urllib.request.build_opener(Redirect())
    request = urllib.request.Request(url, headers={"Accept-Encoding": "identity"})
    parent = os.path.dirname(os.path.abspath(destination))
    fd, temp = tempfile.mkstemp(prefix=".download-", dir=parent)
    try:
        with os.fdopen(fd, "wb") as out, opener.open(request, timeout=10) as response:
            if response.headers.get("Content-Encoding", "identity").lower() != "identity":
                raise ValueError("Compressed response refused")
            length = response.headers.get("Content-Length")
            if length is not None and (int(length) < 0 or int(length) > limit):
                raise ValueError("Download too large or invalid length")
            total = 0
            while True:
                if time.monotonic() > deadline:
                    raise TimeoutError("Download timed out")
                block = response.read1(64 * 1024)
                if not block:
                    break
                total += len(block)
                if total > limit:
                    raise ValueError("Download too large")
                out.write(block)
            if time.monotonic() > deadline:
                raise TimeoutError("Download timed out")
            if length is not None and total != int(length):
                raise ValueError("Incomplete download")
        # Linking fails if destination exists; both paths are on one filesystem.
        os.link(temp, destination)
    finally:
        if os.path.exists(temp):
            os.unlink(temp)
```

Run downloads in a worker with a hard total timeout as well, because connection setup and slow response headers can otherwise outlast a loop check.

### Node: download

```js
import fs from "node:fs/promises";
import path from "node:path";

export async function download(url, destination, allowedHosts,
                               limit = 50 * 1024 * 1024) {
  const signal = AbortSignal.timeout(60000);
  let current = new URL(url);
  let response;
  const dir = await fs.mkdtemp(path.join(path.dirname(path.resolve(destination)), ".download-"));
  const temp = path.join(dir, "data");
  let handle, reader;
  try {
    for (let redirects = 0; ; redirects++) {
      if (current.protocol !== "https:" || !allowedHosts.has(current.hostname) ||
          current.username || current.password ||
          (current.port && current.port !== "443"))
        throw Error("Download address refused");
      response = await fetch(current, {
        redirect: "manual", signal,
        headers: { "Accept-Encoding": "identity" }
      });
      if ([301, 302, 303, 307, 308].includes(response.status)) {
        const location = response.headers.get("location");
        await response.body?.cancel();
        if (!location || redirects >= 3) throw Error("Redirect refused");
        current = new URL(location, current);
        continue;
      }
      break;
    }
    if (!response.ok || !response.body) throw Error("Download failed");
    const encoding = response.headers.get("content-encoding");
    if (encoding && encoding.toLowerCase() !== "identity")
      throw Error("Compressed response refused");
    const length = response.headers.get("content-length");
    if (length !== null &&
        (!/^\d+$/.test(length) || Number(length) > limit))
      throw Error("Download too large or invalid length");

    handle = await fs.open(temp, "wx", 0o600);
    reader = response.body.getReader();
    let total = 0;
    while (true) {
      const { value, done } = await reader.read();
      if (done) break;
      total += value.byteLength;
      if (total > limit) throw Error("Download too large");
      await handle.writeFile(value);
    }
    if (length !== null && total !== Number(length))
      throw Error("Incomplete download");
    await handle.close();
    handle = undefined;
    await fs.link(temp, destination); // Never overwrite an existing file.
  } finally {
    if (reader) await reader.cancel().catch(() => {});
    else if (response?.body && !response.body.locked)
      await response.body.cancel().catch(() => {});
    if (handle) await handle.close();
    await fs.rm(dir, { recursive: true, force: true });
  }
}
```

### Swift: download

```swift
import Foundation

// Keep the delegate alive until completion. The caller should retain this object.
final class LimitedDownload: NSObject, URLSessionDataDelegate {
    private var session: URLSession?
    private var file: FileHandle?
    private let temporary: URL
    private let destination: URL
    private let allowedHosts: Set<String>
    private let limit: Int
    private var received = 0
    private var failure: Error?
    private var redirects = 0
    private var completion: ((Result<URL, Error>) -> Void)?

    init(destination: URL, allowedHosts: Set<String>,
         limit: Int = 50 * 1024 * 1024) {
        self.destination = destination
        self.allowedHosts = allowedHosts
        self.limit = limit
        self.temporary = destination.deletingLastPathComponent()
            .appendingPathComponent(".download-" + UUID().uuidString)
        super.init()
    }

    private func allowed(_ url: URL?) -> Bool {
        guard let url = url, let host = url.host else { return false }
        return url.scheme == "https" && allowedHosts.contains(host) &&
            url.user == nil && url.password == nil &&
            (url.port == nil || url.port == 443)
    }

    func start(_ url: URL, completion: @escaping (Result<URL, Error>) -> Void) {
        self.completion = completion
        guard allowed(url) else {
            finish(.failure(InputError.rejected("Download address refused")))
            return
        }
        let fd = open(temporary.path, O_WRONLY | O_CREAT | O_EXCL, 0o600)
        guard fd >= 0 else {
            finish(.failure(InputError.rejected("Cannot create temporary file")))
            return
        }
        file = FileHandle(fileDescriptor: fd, closeOnDealloc: true)
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 10
        config.timeoutIntervalForResource = 60
        config.urlCache = nil
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        session = URLSession(configuration: config, delegate: self, delegateQueue: queue)
        var request = URLRequest(url: url)
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        session?.dataTask(with: request).resume()
    }

    private func reject(_ task: URLSessionTask, _ message: String) {
        if failure == nil { failure = InputError.rejected(message) }
        task.cancel()
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                    didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode), allowed(http.url) else {
            failure = InputError.rejected("Download response refused")
            completionHandler(.cancel)
            return
        }
        let encoding = http.value(forHTTPHeaderField: "Content-Encoding") ?? "identity"
        guard encoding.lowercased() == "identity",
              response.expectedContentLength <= Int64(limit) else {
            failure = InputError.rejected("Download too large or compressed")
            completionHandler(.cancel)
            return
        }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask,
                    didReceive data: Data) {
        guard failure == nil else { return }
        guard data.count <= limit - received else {
            reject(dataTask, "Download too large")
            return
        }
        do {
            try file?.write(contentsOf: data)
            received += data.count
        } catch {
            failure = error
            dataTask.cancel()
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        redirects += 1
        guard redirects <= 3, allowed(request.url) else {
            reject(task, "Redirect refused")
            completionHandler(nil)
            return
        }
        completionHandler(request)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    didCompleteWithError error: Error?) {
        do {
            if let error = failure ?? error { throw error }
            try file?.close()
            file = nil
            // Fails if the destination already exists.
            try FileManager.default.moveItem(at: temporary, to: destination)
            finish(.success(destination))
        } catch {
            finish(.failure(error))
        }
    }

    private func finish(_ result: Result<URL, Error>) {
        try? file?.close()
        file = nil
        try? FileManager.default.removeItem(at: temporary)
        session?.invalidateAndCancel()
        session = nil
        let callback = completion
        completion = nil
        callback?(result)
    }
}
```

## 3. XML, JSON and images

- Cap raw document size before parsing, for example 10 MiB.
- For XML, reject DTDs and all entity declarations, including external entities. Disable network access in the parser. Cap depth, element count and text length. YAML aliases and similar expansion features need the same limits.
- For JSON, check nesting before calling a recursive parser, and cap array length, object fields and string length. Reject duplicate keys where they could change meaning.
- For images, read dimensions from metadata before decoding. Limit width and height, total pixels, animation frames and total decoded memory. Use thumbnail decoding for large media.

```python
import io
import json
import struct
from xml.parsers import expat

def parse_json(data, max_depth=32, max_nodes=100000):
    if len(data) > 10 * 1024**2:
        raise ValueError("JSON too large")
    text = data.decode("utf-8")
    depth = 0
    quoted = escaped = False
    for c in text:
        if quoted:
            if escaped:
                escaped = False
            elif c == "\\":
                escaped = True
            elif c == '"':
                quoted = False
        elif c == '"':
            quoted = True
        elif c in "[{":
            depth += 1
            if depth > max_depth:
                raise ValueError("JSON too deep")
        elif c in "]}":
            depth -= 1

    def pairs(items):
        out = {}
        for k, v in items:
            if k in out:
                raise ValueError("Duplicate JSON key")
            out[k] = v
        return out

    def constant(value):
        raise ValueError("Invalid JSON number")

    # Bound structural tokens before building the object tree.
    # This conservative scan also limits documents with huge collections.
    stack_quoted = False
    stack_escaped = False
    tokens = 0
    for c in text:
        if stack_quoted:
            if stack_escaped:
                stack_escaped = False
            elif c == "\\":
                stack_escaped = True
            elif c == '"':
                stack_quoted = False
        elif c == '"':
            stack_quoted = True
            tokens += 1
        elif c in ",[{":
            tokens += 1
        if tokens > max_nodes:
            raise ValueError("Too many JSON values")

    return json.loads(text, object_pairs_hook=pairs, parse_constant=constant)

def check_xml(data):
    if len(data) > 10 * 1024**2:
        raise ValueError("XML too large")
    parser = expat.ParserCreate()
    depth = nodes = 0

    def refuse(*args):
        raise ValueError("XML DTDs and entities are refused")

    def start(name, attrs):
        nonlocal depth, nodes
        depth += 1
        nodes += 1 + len(attrs)
        if depth > 32 or nodes > 100000:
            raise ValueError("XML structure exceeds limit")

    def end(name):
        nonlocal depth
        depth -= 1

    def external(*args):
        return 0

    parser.StartDoctypeDeclHandler = refuse
    parser.EntityDeclHandler = refuse
    parser.StartElementHandler = start
    parser.EndElementHandler = end
    parser.ExternalEntityRefHandler = external
    parser.SetParamEntityParsing(expat.XML_PARAM_ENTITY_PARSING_NEVER)
    if parser.Parse(data, True) != 1:
        raise ValueError("Invalid XML")

def check_png(data):
    if len(data) < 24 or data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        raise ValueError("Not a PNG image")
    width, height = struct.unpack(">II", data[16:24])
    if not (0 < width <= 16384 and 0 < height <= 16384):
        raise ValueError("Image dimensions exceed limit")
    if width * height > 40_000_000:
        raise ValueError("Too many image pixels")
    return width, height
```

Use the same checks for other image formats with a format-aware metadata reader, such as ImageIO's `CGImageSourceCopyPropertiesAtIndex` in Swift or a bounded metadata reader in Node. Never decode an untrusted SVG as active content. Bound audio and video duration, frame size and decoder memory as well.

## 4. Processes

- Pass argument lists directly; avoid shell interpolation.
- Set wall-clock, CPU, memory, output-size, open-file and process-count limits. Stop the whole process group on timeout.
- Run untrusted decoders in a sandbox with minimal files, environment variables and network access.
- Limit concurrent jobs and queue sizes. Preserve the user's existing workload limits.

```bash
(
  ulimit -t 30
  ulimit -f 102400
  ulimit -n 128
  ulimit -c 0
  exec python3 -B worker.py
)
```

`ulimit -f` units depend on the shell; check them before relying on a value. Linux containers can enforce memory and process counts with cgroups. macOS does not reliably enforce every `ulimit` memory setting, so monitor resident memory there or use an app sandbox and terminate the worker when it exceeds its budget.

```python
import os
import signal
import subprocess
import tempfile

def run_worker(arguments, timeout=30):
    # The complete output is bounded by the child file-size limit on POSIX.
    import resource

    def limits():
        resource.setrlimit(resource.RLIMIT_CPU, (30, 30))
        resource.setrlimit(resource.RLIMIT_FSIZE, (10 * 1024**2, 10 * 1024**2))
        resource.setrlimit(resource.RLIMIT_NOFILE, (128, 128))

    with tempfile.TemporaryFile() as output:
        p = subprocess.Popen(
            arguments, stdin=subprocess.DEVNULL, stdout=output,
            stderr=subprocess.STDOUT, start_new_session=True,
            preexec_fn=limits,  # POSIX only; use in a dedicated worker.
            env={"PATH": os.defpath, "LANG": "C.UTF-8"},
        )
        try:
            p.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGKILL)
            p.wait()
            raise
        finally:
            # Also stop descendants left behind by the main process.
            try:
                os.killpg(p.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
        if p.returncode:
            raise RuntimeError("Worker failed")
        output.seek(0)
        return output.read(10 * 1024**2)
```

On macOS, enforce additional memory limits with a supervisor. On Windows, use Job Objects. Avoid `preexec_fn` in a multithreaded parent; start a small dedicated launcher instead.

## 5. Local servers and webhooks

- Bind to `127.0.0.1` or `::1` by default. Expose another interface only when the user explicitly chooses to.
- Authenticate every exposed endpoint. Also authenticate sensitive localhost actions; other local programs and malicious web pages can reach loopback services.
- Validate `Host` and `Origin`, avoid wildcard CORS, and protect browser-accessible actions against cross-site requests. Use TLS for non-local connections.
- Limit request bodies (for example 1 MiB), headers, URLs, WebSocket frames and messages. Count streaming bytes as well as checking declared lengths.
- Set header, body, idle and overall request timeouts. Limit concurrent connections globally and per client, and use bounded queues.
- Apply per-client and global rate limits. Return 429 or 503 when overloaded. Trust forwarded client-address headers only from a configured proxy.
- Verify webhook signatures against the raw body using constant-time comparison. Check timestamps and reject replayed event IDs. Acknowledge quickly and place work in a bounded queue.
- Never create an open relay or open proxy: allow only approved destinations, recipients and routes, and require authentication for forwarding.
- Retry with exponential backoff and jitter, cap the number of attempts, and honour `Retry-After`. Do not retry non-idempotent actions unless they have an idempotency key.
- Keep security settings at their defaults when restoring user preferences unless the user deliberately changed those settings.

```js
import http from "node:http";
import { timingSafeEqual } from "node:crypto";

export function createLimitedServer(secret, handle) {
  if (typeof secret !== "string" || secret.length < 32)
    throw Error("A strong authentication secret is required");
  let windowStart = Date.now(), requests = 0;
  const expected = Buffer.from("Bearer " + secret);

  const server = http.createServer({
    maxHeaderSize: 16 * 1024,
    headersTimeout: 5000,
    requestTimeout: 15000,
    keepAliveTimeout: 5000
  }, (req, res) => {
    const reply = code => {
      if (!res.headersSent) res.writeHead(code, { Connection: "close" });
      res.end();
    };
    req.on("error", () => req.destroy());
    if (Date.now() - windowStart >= 1000) {
      windowStart = Date.now();
      requests = 0;
    }
    if (++requests > 100) return reply(429);

    const address = server.address();
    const host = req.headers.host;
    if (!address || typeof address === "string" ||
        ![ "127.0.0.1:" + address.port, "localhost:" + address.port ].includes(host))
      return reply(403);
    if (req.headers.origin && req.headers.origin !== "http://" + host)
      return reply(403);

    const supplied = Buffer.from(req.headers.authorization || "");
    if (supplied.length !== expected.length || !timingSafeEqual(supplied, expected))
      return reply(401);

    const limit = 1024 * 1024;
    const length = req.headers["content-length"];
    if (length !== undefined &&
        (!/^\d+$/.test(length) || Number(length) > limit))
      return reply(413);

    const chunks = [];
    let size = 0, stopped = false;
    req.on("data", chunk => {
      if (stopped) return;
      size += chunk.length;
      if (size > limit) {
        stopped = true;
        reply(413);
        req.resume();
      } else chunks.push(chunk);
    });
    req.on("end", async () => {
      if (stopped) return;
      try {
        await handle(req, res, Buffer.concat(chunks));
      } catch {
        if (!res.headersSent) reply(500);
        else res.destroy();
      }
    });
  });
  server.maxConnections = 32;
  server.maxHeadersCount = 50;
  server.setTimeout(15000, socket => socket.destroy());
  return server.listen(0, "127.0.0.1");
}
```

The example uses a global rate limit. Add per-client limits when serving multiple clients, cap expensive handler work, and replace bearer authentication with signature verification for webhooks from external providers.

## 6. Verify

Use small, harmless fixtures: a normal archive and download, a highly compressed archive, excessive nesting, traversal paths, symbolic links, oversized downloads without a length header, deep JSON, XML entities and an oversized image header. Test servers only on localhost. Check that rejected operations leave no imported output and that existing user files remain unchanged. Keep tests silent and off-screen.

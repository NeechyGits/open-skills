L = {
"01-intro": "Open Skills, by Neech Media. Twelve free skills for AI coding agents like Claude Code and Cursor, now with five upgrades.",
"15-autonomy-dial": "New in one point two: an autonomy dial. Each skill can ask, suggest or act, and never pushes, deletes, sends or spends.",
"16-hand-offs": "Skills hand off: brief writer, the run, then run reviewer. A fail writes its own follow-up brief, capped at two rounds.",
"17-self-improving": "A lesson seen three times becomes a proposed rule for that skill, applied only when you say yes.",
"18-budget-aware": "Token saver is now budget-aware: as you near your limit, it reads less.",
"19-launch-kit": "Before-after shots hands its best pair to social launch kit, which drafts the posts. Nothing is posted.",
"13-fine-print": "Ultimate Lawyer traces every asset to its licence and flags look-alikes before you sell. A risk check, not legal advice.",
"14-business-advanced": "Business Advanced covers A B N, G S T, tax, pricing and hiring, in plain English, with official sources.",
}
if __name__ == "__main__":
    t = 0
    for k, v in L.items(): print(len(v), k); t += len(v)
    print("total", t)

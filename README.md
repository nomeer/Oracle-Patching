# Oracle 19c to 19.33 Patching (RU + CSPU) — Windows

Ready-to-use runbook, checklists, and helper scripts for patching **Oracle 19c on Windows** to **19.33** using Release Update (**39898799**) and CSPU (**40375216**, with OJVM).

## Fixed Execution Order

1. **Phase 0:** Pre-checks, OPatch update (`12.2.0.1.56`), and conflict checks (no downtime).
2. **Phase 1:** Clean shutdown, `STARTUP MOUNT`, RMAN cold backup, full Oracle Home `robocopy` (downtime starts).
3. **Phase 2:** Stop all Oracle services and `msdtc`.
4. **Phase 3:** Apply **RU `39898799`** (`opatch apply`).
5. **Phase 4:** Start DB and run **`datapatch -verbose`** (~19 min in test).
6. **Phase 5:** Repeat shutdown/service stop, then apply **CSPU `40375216`** (`opatch napply`).
7. **Phase 6:** Start DB, run **`datapatch -verbose`** (~2 min in test), run `utlrp.sql` only if invalid count increased, start listener.
8. **Phase 7:** Verify patches, registry, and invalid object count.

> **Important:** Rollback runs in **reverse order** (CSPU fixes first, then RU `39898799`), followed by `datapatch -verbose`.

## Important Notes

- Run **all** Command Prompt scripts as **Administrator**.
- Edit `scripts/00-set-env.bat` once with your production `ORACLE_HOME`, `ORACLE_SID`, and patch/backup paths before running anything.
- **No sensitive data:** Production homes, SIDs, hostnames, and credentials are intentionally parameterized.
- Scripts are designed with explicit confirmation prompts and read-only checks before high-risk operations. Test on QA/non-prod first.

## Publish to GitHub

```bash
git init -b main
git add .
git commit -m "Initial commit: Oracle 19c to 19.33 (RU + CSPU) Windows patching runbook"
git remote add origin https://github.com/<org>/oracle-19c-to-19-33-patching.git
git push -u origin main
```

With GitHub CLI:
```bash
gh repo create <org>/oracle-19c-to-19-33-patching --private --source . --push
```

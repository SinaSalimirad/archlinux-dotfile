# Scripts

System-changing scripts belong here only after their behavior has been reviewed and documented.

Every script that changes system state must:
- explain what it changes;
- support a dry-run where practical;
- avoid destructive defaults;
- require explicit confirmation for privileged operations;
- document a recovery path.

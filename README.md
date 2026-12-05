# gitshield-security-lab

An isolated lab repository for independently testing
[GitShield](https://github.com/sDivyabanu/GitShield).

**Everything here is harmless.** The files only *look* suspicious:

- The "API key" is a random string in a token format. It was never issued by any
  service and grants no access.
- Every URL points to `example.invalid`, a reserved domain that can never resolve.
- No script is ever executed. No workflow can run the unsafe patterns: the
  unsafe workflows are disabled with `if: false` and unreachable triggers.
- There is no real malware, no payload and no destructive command.

The planted test cases and the expected results are listed in
[EXPECTED.md](EXPECTED.md). That file was written before GitShield was run.

Do not use any code from this repository.

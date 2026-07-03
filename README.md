# Mainframe Payroll Batch System

A COBOL + JCL batch processing pipeline that mirrors a real mainframe payroll job:
validates raw employee records, calculates gross/net pay with overtime and tax
withholding, and produces a summary report — with condition-code checking between
steps so a bad batch doesn't cascade into bad output.

## Why this project

Most entry-level mainframe roles are batch-processing shops: read a file, validate
it, transform/calculate something, write output, and stop cleanly if something goes
wrong. This project builds that exact pattern end to end, in both a fast local
development loop (GnuCOBOL) and on a real z/OS mainframe (IBM student access via
TN3270 / ISPF).

## Architecture

```
employees.txt
     |
     v
+-----------+     good records     +-----------+     +-----------+
| VALIDATE  | --------------------> | CALCPAY  | --> |  REPORT   |
+-----------+                       +-----------+     +-----------+
     |
     v
 bad records
 (logged with reason)

If VALIDATE's bad-record rate exceeds 25%, RETURN-CODE 16 is set and
the JCL skips CALCPAY and REPORT entirely (see payroll-run.jcl).
```

## Repository structure

```
.
├── cobol/            GnuCOBOL versions - run locally on Windows/Mac/Linux
│   ├── validate.cbl
│   ├── calcpay.cbl
│   └── report.cbl
├── cobol-zos/         z/OS versions - use DD-name file assignment for real JCL
│   ├── validate-zos.cbl
│   ├── calcpay-zos.cbl
│   └── report-zos.cbl
├── jcl/
│   ├── compile.jcl     compiles and link-edits all three programs
│   └── payroll-run.jcl runs the batch job with condition-code checking
├── sample-data/
│   └── employees.txt   sample input, includes deliberately invalid records
└── docs/
    └── screenshots/    proof of execution on real z/OS (ISPF, job output)
```

## What each program does

**VALIDATE**
- Reads raw employee records (ID, name, hours, rate, tax status)
- Rejects records with a missing ID, non-numeric or zero hours/rate, or an
  invalid tax status code
- Splits input into `employees-good` and `employees-bad`, with each rejected
  record tagged with its rejection reason
- If more than 25% of records fail, sets `RETURN-CODE 16` (hard error) so the
  batch job stops rather than processing a broken run

**CALCPAY**
- Reads validated records only
- Calculates gross pay, with overtime (hours over 40) paid at 1.5x rate
- Applies a simplified tax rate by status (Single 20%, Married 15%)
- Sets `RETURN-CODE 4` (warning) if there were zero records to process

**REPORT**
- Reads calculated records
- Produces a formatted summary: headcount, total gross payroll, total tax
  withheld, total net payroll, average net pay

## Why two COBOL versions

GnuCOBOL (local) and IBM Enterprise COBOL (z/OS) handle file assignment
differently. Locally, `ASSIGN TO "employees.txt"` points straight at a literal
filename for fast iteration. On z/OS, `ASSIGN TO EMPIN` points at a DD name -
the *JCL*, not the program, decides which physical dataset that name resolves
to at run time. This is a deliberate, standard mainframe pattern: the same
compiled program can run against different datasets on different days without
any code changes.

## Condition-code checking (the JCL part)

`payroll-run.jcl` chains all three steps together:

```
STEP1 (VALIDATE) 
STEP2 (CALCPAY)  -- skipped if STEP1 return code != 0
STEP3 (REPORT)   -- skipped if STEP1 or STEP2 return code != 0
```

This was tested by deliberately feeding VALIDATE a batch with a high error
rate, confirming it correctly set RC=16 and that CALCPAY/REPORT were bypassed
rather than running on bad data. See `docs/screenshots/` for proof.

## How to run locally (fast iteration)

```
cd cobol
cobc -x validate.cbl
./validate          (place sample-data/employees.txt alongside the executable)

cobc -x calcpay.cbl
./calcpay

cobc -x report.cbl
./report
```

## How to run on z/OS

1. Upload `cobol-zos/*.cbl` to a PDS, e.g. `HLQ.PAYROLL.COBOL`
2. Upload `jcl/*.jcl` to a PDS, e.g. `HLQ.PAYROLL.JCL`
3. Edit the high-level qualifier (`HLQ`) in both JCL files to match your userid
4. Submit `compile.jcl` first, confirm RC=0 on all compile/link steps
5. Submit `payroll-run.jcl`, review output in SDSF

## Status

- [x] VALIDATE - written, tested locally, produces correct RETURN-CODE
- [x] CALCPAY - written, tested locally, overtime/tax logic verified
- [x] REPORT - written, tested locally, totals verified
- [x] JCL written (compile + run, with condition-code checking)
- [ ] Verified end-to-end on real z/OS (in progress)

## Sample output

```
TOTAL RECORDS READ : 00006
GOOD RECORDS        : 00003
BAD RECORDS         : 00003
RETURN CODE         : 016
```

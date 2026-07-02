# Mainframe Payroll Batch System

A COBOL batch processing pipeline that mirrors a real mainframe payroll job:
validates raw employee records, calculates pay, and produces a summary report.

## Status
🚧 In progress — VALIDATE step complete and tested.

## What VALIDATE does
- Reads employee records from a flat sequential file
- Checks for missing IDs, invalid/zero hours, invalid rates, bad tax codes
- Splits records into employees-good.txt and employees-bad.txt
- If bad records exceed 25% of the batch, sets RETURN-CODE 16 to signal
  the job should stop (mirrors real JCL condition-code checking)

## How to run
1. Compile validate.cbl with GnuCOBOL: cobc -x validate.cbl
2. Place employees.txt in the same folder as the compiled executable
3. Run the executable

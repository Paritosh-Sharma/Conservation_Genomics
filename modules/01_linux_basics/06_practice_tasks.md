---
title: Practice Tasks
parent: Linux Basics
nav_order: 7
---

# Practice Tasks

These exercises will help you understand Linux commands by actually using them.

## Practice Setup

Make a directory called `genomics_project`.

Make these files and folders inside it:

- `samples.txt`
- `metadata.tsv`
- `genes.txt`
- `annotation.gtf`
- `pipeline.log`
- `reads.fastq`
- `reads.fastq.gz`
- `sample_ids.txt`
- `regions.bed`
- `raw_data/`
- `results/`
- `old_results/`

## Task 1

Print the current working directory.

## Task 2

List all files, including hidden files, in long format.

## Task 3

Move into the `raw_data` directory.

## Task 4

Go back to the previous directory.

## Task 5

Create a directory called `analysis`.

## Task 6

Create this nested directory structure in one command:

```text
project/results/final
```

## Task 7

Create two empty files named:

- `notes.txt`
- `run.sh`

## Task 8

Make a copy of `samples.txt` called `samples_backup.txt`.

## Task 9

Rename `notes.txt` to `class_notes.txt`.

## Task 10

Delete a directory called `old_results` and ask for confirmation before deleting files.

## Task 11

Find all `.fastq` files in the current directory and subdirectories.

## Task 12

Display the full contents of `samples.txt`.

## Task 13

Open `metadata.tsv` in a scrollable view.

## Task 14

Show the first 10 lines of `metadata.tsv`.

## Task 15

Show the last 20 lines of `pipeline.log`.

## Task 16

Count the number of lines in `samples.txt`.

## Task 17

Search for the word `BRCA1` in `genes.txt`.

## Task 18

Print lines from `annotation.gtf` that do not start with `#`.

## Task 19

Extract the first column from `metadata.tsv`.

## Task 20

Sort the contents of `sample_ids.txt`.

## Task 21

Count duplicate sample IDs in `sample_ids.txt`.

## Task 22

From `regions.bed`, print column 1 and column 3.

## Task 23

Replace the word `sample` with `control` in a file called `design.txt`.

## Task 24

Make `run_pipeline.sh` executable.

## Task 25

Show the processes running for your current user.

## Task 26

Stop a process with PID `12345`.

## Task 27

Compress `reads.fastq`.

## Task 28

Decompress `reads.fastq.gz`.

## Task 29

Create a compressed archive called `project_backup.tar.gz` from a folder named `project/`.

## Task 30

Copy `sample.fastq.gz` to `/data/project/` on the remote server `bioinfo.server.edu` for the user `student`.

## Task 31

Download a file from a URL and save it as `genome.fa.gz`.

## Task 32

List all files in the current directory that end with `.txt` using a wildcard.

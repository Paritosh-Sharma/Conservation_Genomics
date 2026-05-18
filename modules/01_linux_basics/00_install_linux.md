---
title: Installing Linux or WSL
parent: Linux Basics
nav_order: 1
---

# Installing MobaXterm for the Genomics Workshop (Windows)

## Why Are We Using MobaXterm?

For this workshop, we need access to a:

```text
Linux terminal
```

because most genomics and bioinformatics tools run in Linux.

Instead of installing:

❌ Ubuntu dual boot  
❌ WSL (Windows Subsystem for Linux)  
❌ Virtual Machines

we will use:

# MobaXterm

MobaXterm provides:

✅ Linux-like terminal on Windows  
✅ Easy file management  
✅ SSH support  
✅ Built-in Unix commands  
✅ Beginner-friendly interface

It is lightweight and quick to install.

For this workshop:

> MobaXterm will act like our Linux environment.

---

# Step 1: Download MobaXterm

Go to:

[Mobaxterm](https://mobaxterm.mobatek.net/download-home-edition.html)

Download:

# MobaXterm Home Edition

Choose:

```text
Installer Edition
```

---

# Step 2: Extract the ZIP File

After downloading:

Locate:

```text
MobaXterm_Installer.zip
```

Right click:

```text
Extract All
```

This creates a folder.

Example:

```text
MobaXterm_Installer_vXX/
```

---

# Step 3: Launch MobaXterm

Open the extracted folder.

Double click:

```text
MobaXterm.exe
```

MobaXterm should open.

You will see:

```text
Terminal window
```

Congratulations 🎉

You now have a Linux-like environment.

---

# Step 4: Start a Local Terminal

Click:

```text
Start local terminal
```

OR

```text
Session
↓
Shell
```

A terminal window opens.

You should see something like:

```text
bash
```

or

```text
$
```

This means the shell is working.

---

# Step 5: Test Basic Commands

Try:

## Check current folder

```bash
pwd
```

---

## List files

```bash
ls
```

---

## Create a folder

```bash
mkdir test_folder
```

---

## Enter folder

```bash
cd test_folder
```

---

## Go back

```bash
cd ..
```

If these commands work:

✅ MobaXterm is working correctly.

---

# Step 6: File Browser

One cool feature of MobaXterm:

On the **left panel**, you will see:

```text
File explorer
```

This makes moving files much easier.

Useful for:
- FASTQ files
- BAM files
- reports
- datasets

---

# Workshop Folder Setup

Create a workshop directory:

```bash
mkdir genomics_workshop
cd genomics_workshop
```

We will work inside this folder during the workshop.

---

# Important Note

MobaXterm gives us:

```text
Linux terminal experience
```

But it is **not full Ubuntu**.

For this workshop:

✅ perfectly fine  
✅ lightweight  
✅ easy for beginners

---

# Common Beginner Problems

## Command Not Found

Usually because software is not installed yet.

We will fix this using:

```text
Conda
```

during the workshop.

---

## Terminal Closed Accidentally

Just reopen:

```text
MobaXterm.exe
```

---

## Confused by Linux Commands?

Do not worry.

We will learn step-by-step.

No prior Linux experience required.

---

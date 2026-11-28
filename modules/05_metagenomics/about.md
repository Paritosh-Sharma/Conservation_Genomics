---
title: Why this module matters
parent: Metagenomics
nav_order: 1
---

# Why This Module Matters

## Most Microbes Cannot Be Grown in the Lab

For over a century, microbiology meant growing microbes on a plate.

But most microbes in nature **cannot be cultured** with standard methods.
For many environments, the share that can be grown is estimated at only a few percent.

Metagenomics skips the culturing step.
We extract **all the DNA** from a sample and sequence it.

---

# What Can Metagenomics Tell Us?

| Question | Approach | Example |
|---|---|---|
| Who is there? | taxonomic profiling | Which bacteria live in this gut? |
| How many? | relative abundance | Did *Klebsiella* bloom after antibiotics? |
| How diverse? | alpha and beta diversity | Is this community less diverse than a healthy one? |
| What can they do? | functional annotation | Can this community digest dietary fibre? |
| Are there dangerous genes? | resistance gene screening | Are carbapenem resistance genes present? |
| Are there new organisms? | assembly and binning | Is there a genome no one has seen before? |

---

# Where Is Metagenomics Used?

- **human health:** gut microbiome, infections, antibiotic effects
- **One Health and surveillance:** antibiotic resistance in hospitals, sewage and rivers
- **agriculture:** soil health, livestock microbiomes
- **environment:** oceans, lakes, polluted sites
- **biodiversity:** environmental DNA (eDNA) to detect animals from water or soil samples

---

# The Story We Will Analyze

A clinic collects stool samples from 6 people:

```text
H1, H2, H3   healthy
A1, A2, A3   recently treated with antibiotics
```

The clinic asks:

> How did antibiotics change the gut community?
> Are resistance genes more common after treatment?

By the end of this module you will answer with data, and then check your answers against the true composition of the samples.

---

# What Makes Metagenomics Different

In Module 03 we had **one genome** and a reference to compare with.

In metagenomics we have:

- **many genomes mixed together**, in unknown proportions
- organisms that may be **missing from every database**
- reads that come from **different species but look similar**

Every step of the workflow is designed around these problems.

---

[Start with Lesson 1: Introduction to Metagenomics](01_metagenomics_overview.md)

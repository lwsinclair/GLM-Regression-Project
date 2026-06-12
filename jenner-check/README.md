# Jenner compatibility tests

This directory was added by a pull request from the
[Jenner](https://jenneranalytics.com) project. Each `tNNN_*` subdirectory
is a small SAS bundle drawn from code in this repository. Jenner runs SAS
code through an API, and these bundles let you confirm that the SAS in
`GLM 1 Homework.sas` produces the same results on Jenner as it does in
your own SAS session.

## What's in here

```
jenner-check/
├── README.md                    # this file
├── run_jenner.sh                # Mac / Linux runner (bundle-aware)
├── run_jenner.bat               # Windows runner (single script)
├── run_jenner.sas               # Base SAS runner (%jenner_run / %jenner_check_all)
├── t001_sql_gradrates_join/
│   ├── script.sas               # the SAS under test
│   ├── autoexec.sas             # sample data + options, prepended at run time
│   ├── input/                   # data files the script reads (if any)
│   ├── expected/                # the log + listing Jenner produced
│   │   ├── log.txt
│   │   ├── output.txt
│   │   └── files.md             # links to any generated artifacts (expire)
│   ├── expected.json            # the stable fields a re-run should reproduce
│   └── meta.json                # which source file the bundle came from
└── t002_… … t006_…
```

The original homework reads its data from an external `IPEDS` libname that
isn't part of this repo, so each bundle ships a small set of
IPEDS-shaped sample tables in its `autoexec.sas`. That keeps every bundle
self-contained — it runs on its own with nothing else installed.

## How to run it

**Mac / Linux** (runs every bundle and prints a pass/fail summary):

```bash
cd jenner-check
./run_jenner.sh --all          # run all bundles
./run_jenner.sh t001_sql_gradrates_join   # run just one
```

**Windows** (submits a single script):

```bat
run_jenner.bat t001_sql_gradrates_join\script.sas
```

**Base SAS** (SAS 9.4 M5+; uses PROC HTTP + the JSON libname engine):

```sas
%include 'run_jenner.sas';
%jenner_check_all();           /* walk every bundle, compare to expected.json */
```

Or skip the scripts entirely and paste any `script.sas` into the hosted
workspace at [jenneranalytics.com](https://jenneranalytics.com).

Each runner needs only `curl` (Mac/Linux/Windows ship it) or, for the
SAS path, a SAS session with internet access.

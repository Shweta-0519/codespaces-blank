AI-Assisted Emulation Regression Log Analyzer

Project Overview

The AI-Assisted Emulation Regression Log Analyzer is a Python-based tool integrated with Google's Gemini Generative AI to analyze emulation regression results and provide AI-assisted debugging recommendations.

The project combines traditional Python-based regression log parsing with Generative AI to help identify test failures, generate possible failure hypotheses, and recommend debugging steps.

Key Features

* Parses emulation regression logs using Python.
* Identifies PASS and FAIL test results.
* Calculates total tests, passed tests, failed tests, and pass percentage.
* Identifies failed tests and their associated error messages.
* Integrates Google Gemini API for AI-powered failure analysis.
* Generates separate failure hypotheses and debugging recommendations for failed tests.
* Automatically generates a consolidated regression report in regression_report.txt.

Technologies Used

* Programming language: Python
* Google Gemini Generative AI API
* Python SDK for Gemini
* Gemini 3.5 Flash-Lite (Model)
* Development Environment: GitHub Codespaces
* Editor: VS Code
* Version control: Git and Github

Emulation Test Scenarios

The sample regression log includes:

Test	    Description
DVFS	    Dynamic Voltage and Frequency Scaling
ITD	        Telemetry data test scenario
PkgC	    Package C-state test
Pmax	    Pmax test scenario
Thermal Th.	Thermal test scenario
RAPL        Running average power limit test

Sample Regression Results

* Total tests: 6
* Passed tests: 3
* Failed tests: 3
* Pass percentage: 50%

The sample failures include RAPL, ITD and Pmax.

AI-Powered Failure Analysis

Gemini analyzes the failed test information and generates:

* Failure hypotheses
* Potential causes of failure
* Recommended debugging steps
* Suggestions for further investigation

The AI-generated recommendations are intended to assist debugging and require engineering verification.

Project Structure

Emulation_AI_Analyzer/
│
├── analyzer.py
├── regression.log
├── regression_report.txt
└── SystemVerilog_examples/

## How to Run
After cloning repository.
1. Open the project in GitHub Codespaces or VS code.
2. Configure the Gemini API key as an environment secret named GEMINI_API_KEY.
3. Ensure the required Gemini Python SDK is installed.
4. Execute:
python analyzer.py
5. View the regression summary and Gemini analysis in the terminal.
6. Open regression_report.txt to view the consolidated report.

Project Objective

The objective is to explore the application of Generative AI in semiconductor pre-silicon emulation validation, particularly in regression log analysis and AI-assisted debugging.

This project demonstrates the integration of Python automation, emulation domain knowledge, and Generative AI.

##System Architecture
The tool analyzes emulation regression logs using Python
and Google Gemini Generative AI.

1. Input: Emulation regression log file.
2. Log Parsing: Python extracts test names, PASS/FAIL status,
   and failure messages.
3. Regression Summary: Calculates total tests, pass count,
   fail count, and pass percentage.
4. AI Analysis: Gemini analyzes failure messages and provides
   possible root causes and debugging suggestions.
5. Output: Consolidated regression summary and AI-assisted
   failure analysis.

## Key Features

- Automated emulation regression log parsing.
- Identification of PASS and FAIL test cases.
- Regression statistics and pass percentage calculation.
- Extraction of failure messages.
- Gemini-powered AI failure analysis.
- Possible root-cause identification.
- AI-assisted debugging recommendations.
- Python-based and modular implementation.

## Sample Regression Results
The analyzer processes five emulation regression tests:

| Test | Result |
|---|---|
| DVFS | PASS |
| ITD | FAIL |
| Package C | PASS |
| Pmax | FAIL |
| Thermal | PASS |
| RAPL | FAIL |

### Regression Summary
- Total Tests:6 
- Passed: 3
- Failed: 3
- Pass Percentage: 50%

### Failure Details
- ITD: Timeout waiting for expected completion.
- Pmax: Expected status did not match observed status.

## AI-Assisted Failure Analysis
Google Gemini Generative AI is integrated to analyze
failed emulation test cases.

The AI analysis provides:
- Interpretation of failure messages.
- Possible failure causes.
- Suggested debugging directions.
- Recommendations for further investigation.

The AI-generated analysis is intended to assist debugging
and does not replace actual RTL or hardware-level verification.
⸻

Author: Personal Engineering Project
Domain: Semiconductor Pre-Silicon Emulation Validation | Python | Generative AI

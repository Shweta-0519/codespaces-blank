import json
import os       ##python's os lib will retrieve gemini api key
from google import genai    ##SDK import

api_key = os.getenv("GEMINI_API_KEY")   ##API key retrieval

if not api_key:
    raise ValueError("Gemini API key not found")

client = genai.Client(api_key = api_key)        ##establish/initialize Gemini API client
with open("regression.log", "r") as file:
    data = file.readlines()
    test_name= ""
    Total_test=0
    pass_test=0
    fail_test=0
    failed_test= {}
    current_test= ""
    current_status= ""
    failed_testCases= []
    all_tests = []
    
    for line in data:
        line= line.strip()
        if line.startswith("TEST:"):
            current_test= line.split(":",1)[1].strip()
            Total_test +=1

        elif line.startswith("STATUS:"):
            current_status= line.split(":",1)[1].strip()

            if current_status == "FAIL":
                fail_test += 1
            elif current_status == "PASS":
                pass_test += 1

        elif line.startswith("ERROR:"):
            error_message = line.split(":",1)[1].strip()
            failed_test[current_test] = error_message
    print("failure details : ",failed_test)
    json_data = json.dumps(failed_test, indent=4)
    print("\n JSON output:", json_data)
    print("Debug2: ",current_test," ", error_message)

    prompt = f"""
    Hi Ms. Emulation Validation Engineer.
    Analyze the following regression failures.
    Identify:
    1. Possible failure patterns.
    2. Potential reason for each failure.
    3. Recommended debugging steps.

    Emulation Domain Context:
    1. DVFS: 
    Dynamic Voltage and Frequency Scaling Validation

    2. RAPL: 
    Running Average Power Limit validation

    3. P-max: 
    Peak Power Management validation

    4. Package C: 
    Package C-states validation

    5. Thermal Throttling: 
    TCC activation and PROCHOT validation

    6. ITD: 
    In-band Telemetry Data validation

    Analysis Instructions:
    - Analyse PASS and FAIL result.
    - Identify possible failure patterns.
    - Explain potential failure causes.
    - Recommend practical debugging steps.
    - Separate observed failures from hypotheses.

    Regression failure data:
    {json_data}
    """

    print("\n LLM Prompt:")
    print(prompt)

    response = client.models.generate_content(
        model="gemini-3.5-flash-lite",
      contents = prompt
   )

    print("\nGemini AI Analysis:")

    print(response.text)
    print("\nReport saves successfully as regression_report.txt")

    pass_percentage = (pass_test/Total_test)*100  
    print("Total test:",Total_test)
    print("PASS TEST:",pass_test)
    print("Fail test:", fail_test)
    print("Percentage pass:",pass_percentage)

    for test,error in failed_test.items():
        print("Test:", test, "\n", "Error:",error)

    report_content = f"""
    EMULATION REGRESSION ANALYSIS REPORT

    1. REGRESSION SUMMARY

    Total Tests: {Total_test}
    Passed Tests: {pass_test}
    Failed Tests: {fail_test}
    Pass Percentage: {pass_percentage}%

    2. FAILED TEST DETAILS
    """

    for test, error in failed_test.items():
        report_content += f"\n{test}: {error}\n"

    report_content += """

    3. GEMINI AI FAILURE ANALYSIS
    """

    report_content += response.text

    with open("regression_report.txt","w") as file:
        file.write(report_content)

    print("\nReport saves successfully as regression_report.txt")
    

            
import json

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
            ##print("Debug: ",current_test," ", error_message)
    print("failure details : ",failed_test)
    json_data = json.dumps(failed_test, indent=4)
    print("\n JSON output:", json_data)

    prompt = f"""
    Hi Ms. Emulation Validation Engineer.
    Analyze the following regression failures.
    Identify:
    1. Possible failure patterns.
    2. Potential reason for each failure.
    3. Recommended debugging steps.

    Regression failure data:
    {json_data}
    """

    print("\n LLM Prompt:")
    print(prompt)


    pass_percentage = (pass_test/Total_test)*100  
    print("Total test:",Total_test)
    print("PASS TEST:",pass_test)
    print("Fail test:", fail_test)
    print("Percentage pass:",pass_percentage)

    for test,error in failed_test.items():
        print("Test:", test, "\n", "Error:",error)
    

            
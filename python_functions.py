def calculator(num1, num2):
    """
    Performs arithmetic on two numbers based on user-selected operator.
    Returns the result or an error message string.
    """
    operator = input("Enter an operator (+, -, *, /): ").strip()

    if operator == '+':
        return num1 + num2
    elif operator == '-':
        return num1 - num2
    elif operator == '*':
        return num1 * num2
    elif operator == '/':
        if num2 == 0:
            return "Error: Cannot divide by zero."
        return num1 / num2
    else:
        return f"Error: '{operator}' is not a valid operator. Use +, -, *, or /"


# --- Main program with while loop ---

print("=== Simple Calculator ===")
print("Type 'quit' at any prompt to exit.\n")

while True:
    # Get num1
    user_input = input("Enter first number (or 'quit'): ").strip()
    if user_input.lower() == 'quit':
        print("Goodbye!")
        break
    try:
        num1 = float(user_input)
    except ValueError:
        print("Invalid number. Please try again.\n")
        continue

    # Get num2
    user_input = input("Enter second number (or 'quit'): ").strip()
    if user_input.lower() == 'quit':
        print("Goodbye!")
        break
    try:
        num2 = float(user_input)
    except ValueError:
        print("Invalid number. Please try again.\n")
        continue

    # Call the function and print the result
    result = calculator(num1, num2)
    print(f"\nResult: {result}\n")
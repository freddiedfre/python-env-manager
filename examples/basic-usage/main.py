import sys
import requests

def main():
    print(f"Python Version: {sys.version}")
    print(f"Requests Version: {requests.__version__}")
    print("Environment is correctly set up!")

if __name__ == "__main__":
    main()

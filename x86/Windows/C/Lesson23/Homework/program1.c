#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main() {
    for (;;) {
        menuStart:
        fputs("Welcome to the menu.\nType weather (w) for the current weather.\nType appointments (apt) for appointment"
                "reminders.\nType message (msg) for a positive message.\nType animal facts (af) to hear a fact about beetles.\n"
                "Type array (arr) to start the array program. Type exit (e) else to exit.\n$> ", stdout);

        char szUserChoice[256];
        fgets(szUserChoice, 256, stdin);
        int userChoice;
        if (strstr(szUserChoice, "weather") != 0 || strstr(szUserChoice, "w") != 0) {
            fputs("The weather is tornado levels of scary!\n\n", stdout);   
        } else if (strstr(szUserChoice, "appointments") != 0 || strstr(szUserChoice, "apt") != 0) {
            fputs("You have a doctors appointment on the 17th.\n\n", stdout);
        } else if (strstr(szUserChoice, "message") != 0 || strstr(szUserChoice, "msg") != 0) {
            fputs("You are a good person. Have a pleasent day.\n\n", stdout);
        } else if (strstr(szUserChoice, "animal facts") != 0 || strstr(szUserChoice, "af") != 0) {
            fputs("And how many times would you like to hear this fact?\n$> ", stdout);
            fgets(szUserChoice, 256, stdin);
            userChoice = atoi(szUserChoice);
            for (int i = 0; i < userChoice; ++i) {
                fputs("Beatles have wings!!!\n", stdout);
            }
            fputs("\n", stdout);
        } else if (strstr(szUserChoice, "array") != 0 || strstr(szUserChoice, "arr") != 0) {
            fputs("Welcome to Array Maker. Please input the size of the array (max 50)\n$> ", stdout);
            char input[16];
            fgets(input, 16, stdin);
            int arraySize = atoi(input);
            int theArray[50] = {0};
            for (;;) {
                fputs("\n\n----------------------------------------\n"
                        "Press 1 to store a value in the array.\nPress 2 to get an index from the array.\n"
                        "Press 3 to print the entire array.\nPress 4 to quit.\n$> ", stdout);
                fgets(input, 16, stdin);
                int option = atoi(input);
                switch (option) {
                    case 1: {
                        fputs("Input the index to store: ", stdout);
                        fgets(input, 16, stdin);
                        int index = atoi(input);
                        fputs("Input the value to store: ", stdout);
                        fgets(input, 16, stdin);
                        int value = atoi(input);
                        theArray[--index] = value;
                    } break;
                    case 2: {
                        fputs("Input the index to retrieve: ", stdout);
                        fgets(input, 16, stdin);
                        int index = atoi(input);
                        int value = theArray[index - 1];
                        printf("%d : %d", index, value);
                    } break;
                    case 3: {
                        for (int i = 0; i < arraySize; ++i) {
                            printf("\n%d : %d", i + 1, theArray[i]);
                        }
                    } break;
                    case 4: {
                        goto menuStart;
                    } 
                    default: {
                        fputs("That option is invalid.\n\n", stdout);
                    }
                }
            }
        } else if (strstr(szUserChoice, "exit") != 0 || strstr(szUserChoice, "e") != 0) {
            return 0;
        }
    }
}
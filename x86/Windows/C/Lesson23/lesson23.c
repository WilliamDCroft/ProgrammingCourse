#include <stdio.h>
#include <string.h>

int main() {
    char message[14];
    *message = 'Y';
    message[1] = 'o';
    message[2] = 0;
    char messageTwo[] = {'H', 'i', 0};
    char messageThree[3] = {'H', 'i', 0};

    char messageFour[] = "I am a string!";
    char* messageFive = "I am also a string!";
    printf("%llu\n", sizeof (messageFive));

    char* stringOne = "Apple";
    char* stringTwo = "Banana";
    if (stringOne == stringTwo) {
        fputs("string one and string two are the same!\n", stdout);
    } else {
        fputs("string one and string two are NOT the same!\n", stdout);
    }

    char* stringThree = stringOne;
    char stringFour[7];
    //memcpy(stringFour, stringTwo, 7);
    strcpy(stringFour, stringTwo);
    printf("%llu\n", strlen(stringFour));

    if (stringOne == stringThree) {
        fputs("string one and string three are the same!\n", stdout);
    } else {
        fputs("string one and string three are NOT the same!\n", stdout);
    }

    if (stringTwo == stringFour) {
        fputs("string two and string four are the same!\n", stdout);
    } else {
        fputs("string two and string four are NOT the same!\n", stdout);
    }

    fputs("----------\n", stdout);

    if (strcmp(stringOne, stringTwo) == 0) {
        fputs("string one and string two contents are the same!\n", stdout);
    } else {
        fputs("string one and string two contents are NOT the same!\n", stdout);
    }

    if (strcmp(stringOne, stringThree) == 0) {
        fputs("string one and string three contents are the same!\n", stdout);
    } else {
        fputs("string one and string three contents are NOT the same!\n", stdout);
    }

    if (strcmp(stringTwo, stringFour) == 0) {
        fputs("string two and string four contents are the same!\n", stdout);
    } else {
        fputs("string two and string four contents are NOT the same!\n", stdout);
    }
    
    return 0;
}

// compile instructions
// cl .\lesson23.c
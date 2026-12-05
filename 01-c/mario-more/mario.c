#include <cs50.h>
#include <stdio.h>

int get_height(void);
void print_pyramid(int height);
void print_chars(char c, int count);

int main(void)
{
    int height = get_height();
    print_pyramid(height);
    return 0;
}

int get_height(void)
{
    int height;
    do
    {
        height = get_int("Height: ");
    }
    while (height < 1 || height > 8);
    return height;
}

void print_pyramid(int height)
{
    for (int i = 1; i <= height; i++)
    {
        print_chars(' ', height - i);
        print_chars('#', i);
        printf("  ");
        print_chars('#', i);
        printf("\n");
    }
}

void print_chars(char c, int count)
{
    for (int i = 0; i < count; i++)
    {
        printf("%c", c);
    }
}

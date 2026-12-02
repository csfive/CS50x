#include <stdint.h>
#include <stdio.h>

const int BLOCK_SIZE = 512;

int main(int argc, char *argv[])
{
    if (argc != 2)
    {
        printf("Usage: ./recover IMAGE\n");
        return 1;
    }

    FILE *input = fopen(argv[1], "rb");
    if (input == NULL)
    {
        printf("Could not open file.\n");
        return 1;
    }

    uint8_t buffer[BLOCK_SIZE];
    FILE *out = NULL;
    char filename[8];
    int count = 0;
    while (fread(buffer, BLOCK_SIZE, 1, input) == 1)
    {
        if (buffer[0] == 0xff && buffer[1] == 0xd8 && buffer[2] == 0xff && buffer[3] >= 0xe0 &&
            buffer[3] <= 0xef)
        {
            if (out != NULL)
            {
                fclose(out);
            }

            snprintf(filename, sizeof(filename), "%03i.jpg", count++);
            out = fopen(filename, "wb");
            if (out == NULL)
            {
                fclose(input);
                return 1;
            }
        }

        if (out != NULL)
        {
            fwrite(buffer, BLOCK_SIZE, 1, out);
        }
    }

    if (out != NULL)
    {
        fclose(out);
    }
    fclose(input);
}

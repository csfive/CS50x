#include "helpers.h"
#include <math.h>

void copy_image(int height, int width, RGBTRIPLE src[height][width], RGBTRIPLE dst[height][width]);
BYTE sobel(int gx, int gy);

// Convert image to grayscale
void grayscale(int height, int width, RGBTRIPLE image[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            int avg =
                round((image[i][j].rgbtRed + image[i][j].rgbtGreen + image[i][j].rgbtBlue) / 3.0);
            image[i][j].rgbtRed = avg;
            image[i][j].rgbtGreen = avg;
            image[i][j].rgbtBlue = avg;
        }
    }
}

// Reflect image horizontally
void reflect(int height, int width, RGBTRIPLE image[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width / 2; j++)
        {
            RGBTRIPLE temp = image[i][j];
            image[i][j] = image[i][width - 1 - j];
            image[i][width - 1 - j] = temp;
        }
    }
}

// Blur image
void blur(int height, int width, RGBTRIPLE image[height][width])
{
    RGBTRIPLE copy[height][width];
    copy_image(height, width, image, copy);

    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            int sumRed = 0;
            int sumGreen = 0;
            int sumBlue = 0;
            int count = 0;

            for (int di = -1; di <= 1; di++)
            {
                for (int dj = -1; dj <= 1; dj++)
                {
                    int ni = i + di;
                    int nj = j + dj;
                    if (ni >= 0 && ni < height && nj >= 0 && nj < width)
                    {
                        sumRed += copy[ni][nj].rgbtRed;
                        sumGreen += copy[ni][nj].rgbtGreen;
                        sumBlue += copy[ni][nj].rgbtBlue;
                        count++;
                    }
                }
            }

            image[i][j].rgbtRed = round(sumRed * 1.0 / count);
            image[i][j].rgbtGreen = round(sumGreen * 1.0 / count);
            image[i][j].rgbtBlue = round(sumBlue * 1.0 / count);
        }
    }
}

// Detect edges
void edges(int height, int width, RGBTRIPLE image[height][width])
{
    RGBTRIPLE copy[height][width];
    copy_image(height, width, image, copy);

    const int GX[3][3] = {{-1, 0, 1}, {-2, 0, 2}, {-1, 0, 1}};
    const int GY[3][3] = {{-1, -2, -1}, {0, 0, 0}, {1, 2, 1}};

    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            int gxRed = 0;
            int gxGreen = 0;
            int gxBlue = 0;
            int gyRed = 0;
            int gyGreen = 0;
            int gyBlue = 0;

            for (int di = -1; di <= 1; di++)
            {
                for (int dj = -1; dj <= 1; dj++)
                {
                    int ni = i + di;
                    int nj = j + dj;
                    if (ni >= 0 && ni < height && nj >= 0 && nj < width)
                    {
                        int gx = GX[di + 1][dj + 1];
                        int gy = GY[di + 1][dj + 1];
                        RGBTRIPLE pixel = copy[ni][nj];

                        gxRed += pixel.rgbtRed * gx;
                        gyRed += pixel.rgbtRed * gy;
                        gxGreen += pixel.rgbtGreen * gx;
                        gyGreen += pixel.rgbtGreen * gy;
                        gxBlue += pixel.rgbtBlue * gx;
                        gyBlue += pixel.rgbtBlue * gy;
                    }
                }
            }

            image[i][j].rgbtRed = sobel(gxRed, gyRed);
            image[i][j].rgbtGreen = sobel(gxGreen, gyGreen);
            image[i][j].rgbtBlue = sobel(gxBlue, gyBlue);
        }
    }
}

void copy_image(int height, int width, RGBTRIPLE src[height][width], RGBTRIPLE dst[height][width])
{
    for (int i = 0; i < height; i++)
    {
        for (int j = 0; j < width; j++)
        {
            dst[i][j] = src[i][j];
        }
    }
}

BYTE sobel(int gx, int gy)
{
    int value = round(sqrt(gx * gx + gy * gy));
    return (value > 255) ? 255 : value;
}

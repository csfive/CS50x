from cs50 import get_string


def main():
    text = get_string("Text: ")
    grade = compute_grade(text)

    if grade < 1:
        print("Before Grade 1")
    elif grade >= 16:
        print("Grade 16+")
    else:
        print(f"Grade {grade}")


def compute_grade(text):
    letters = sum(c.isalpha() for c in text)
    words = len(text.split())
    sentences = sum(c in ".!?" for c in text)

    l_avg = letters / words * 100
    s_avg = sentences / words * 100
    return round(0.0588 * l_avg - 0.296 * s_avg - 15.8)


if __name__ == "__main__":
    main()

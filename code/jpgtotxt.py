from PIL import Image

input_image_file = "code\image.jpg"
output_text_file = "code\output_binary.txt"

try:
    image = Image.open(input_image_file)
    image = image.convert("RGB")

    pixels = list(image.getdata())
    width, height = image.size
    pixels = [pixels[i * width:(i + 1) * width] for i in range(height)]

    with open(output_text_file, "w") as file:
        for row in pixels:
            for r, g, b in row:
                file.write(f"{bin(r)[2:].zfill(8)}{bin(g)[2:].zfill(8)}{bin(b)[2:].zfill(8)}\n")

    print(f"Pixel data saved successfully to {output_text_file}")
except Exception as e:
    print(f"An error occurred: {e}")

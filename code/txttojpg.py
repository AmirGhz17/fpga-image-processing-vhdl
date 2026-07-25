import numpy as np
from PIL import Image

input_text_file = "output_binarycopy.txt"
output_image_file = "output_image.jpg"

try:
    with open(input_text_file, "r") as file:
        lines = file.readlines()

    pixels = []
    for line in lines:
        if line.strip():
            line = line.strip()
            r = int(line[0:8], 2)
            g = int(line[8:16], 2)
            b = int(line[16:24], 2)
            pixels.append((r, g, b))

    width = int(len(pixels) ** 0.5)
    height = len(pixels) // width
    image_array = np.array(pixels, dtype=np.uint8).reshape((height, width, 3))

    image = Image.fromarray(image_array, mode="RGB")
    image.save(output_image_file)

    print(f"Image saved successfully to {output_image_file}")
except Exception as e:
    print(f"An error occurred: {e}")

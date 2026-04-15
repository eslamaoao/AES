

key_file_path = r"D:\Verification\AES\UVM\key.txt"
output_file_path = r"D:\Verification\AES\UVM\output.txt"

from Crypto.Cipher import AES

with open(key_file_path, 'r') as file:
    data_hex = file.readline().strip()  # Read the data hex string
    key_hex = file.readline().strip()  # Read the key hex string

data = bytes.fromhex(data_hex)
key = bytes.fromhex(key_hex)

cipher = AES.new(key, AES.MODE_ECB)

ciphertext = cipher.encrypt(data)

with open(output_file_path, 'w') as file:
    file.write(ciphertext.hex())
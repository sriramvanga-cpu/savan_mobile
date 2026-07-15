import base64
import hashlib
from cryptography.fernet import Fernet

class EndToEndEncryption:
    def __init__(self, key: str):
        # Derives a valid Fernet key from the user-specific master secret
        hashed = hashlib.sha256(key.encode()).digest()
        self.fernet_key = base64.urlsafe_b64encode(hashed)
        self.cipher = Fernet(self.fernet_key)

    def encrypt(self, plain_text: str) -> str:
        """
        Encrypts plaintext data to a base64 encoded Fernet token.
        """
        return self.cipher.encrypt(plain_text.encode()).decode()

    def decrypt(self, encrypted_text: str) -> str:
        """
        Decrypts base64 Fernet token back to plaintext.
        """
        return self.cipher.decrypt(encrypted_text.encode()).decode()

    def generate_hash(self, plain_text: str) -> str:
        """
        Generates SHA-256 integrity hash.
        """
        return hashlib.sha256(plain_text.encode()).hexdigest()

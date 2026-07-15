from cryptography.fernet import Fernet
from sqlalchemy.orm import Session
from app.infrastructure.database.models import Session as UserSession

class KeyRotator:
    @staticmethod
    def rotate_session_tokens(db: Session, old_key: str, new_key: str) -> int:
        """
        Decrypts all database session tokens using old key and re-encrypts with new key.
        Useful for scheduled cryptographic secrets rotations.
        """
        old_fernet = Fernet(old_key.encode())
        new_fernet = Fernet(new_key.encode())
        
        sessions = db.query(UserSession).all()
        rotated_count = 0
        
        for sess in sessions:
            try:
                # 1. Decrypt access token
                plain_access = old_fernet.decrypt(sess.access_token.encode()).decode()
                # 2. Decrypt refresh token
                plain_refresh = old_fernet.decrypt(sess.refresh_token.encode()).decode()
                
                # 3. Re-encrypt with new key
                sess.access_token = new_fernet.encrypt(plain_access.encode()).decode()
                sess.refresh_token = new_fernet.encrypt(plain_refresh.encode()).decode()
                
                rotated_count += 1
            except Exception:
                # Skip session if it was not encrypted with the old key
                continue
                
        if rotated_count > 0:
            db.commit()
            
        return rotated_count

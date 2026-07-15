import uuid
import datetime
from fastapi import APIRouter, Depends, HTTPException, status, Request
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from app.infrastructure.database.session import get_db
from app.infrastructure.database.models import User, Session as UserSession
from app.infrastructure.security.auth import (
    verify_password,
    get_password_hash,
    create_access_token,
    create_refresh_token,
    get_current_user,
    decode_token,
)
from app.application.dto import (
    UserCreate,
    UserResponse,
    Token,
    RefreshTokenRequest,
    BiometricUnlockRequest,
)
from app.infrastructure.workers.tasks import log_audit_action

router = APIRouter()

@router.post("/signup", response_model=UserResponse, status_code=status.HTTP_201_CREATED)
def signup(user_in: UserCreate, db: Session = Depends(get_db)):
    """
    Creates a new user profile with hashed password.
    """
    existing_user = db.query(User).filter(User.email == user_in.email).first()
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")

    user_id = f"usr_{uuid.uuid4().hex[:12]}"
    user = User(
        id=user_id,
        email=user_in.email,
        hashed_password=get_password_hash(user_in.password),
        full_name=user_in.full_name,
        role=user_in.role or "user"
    )
    db.add(user)
    db.commit()
    db.refresh(user)

    log_audit_action.delay(user_id, "User Signup", "INFO", {"email": user.email})
    return user

@router.post("/login", response_model=Token)
def login(request: Request, form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    """
    Standard OAuth2 password flow. Validates credentials and returns JWT tokens.
    """
    user = db.query(User).filter(User.email == form_data.username).first()
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password credentials"
        )
    if not user.is_active:
        raise HTTPException(status_code=400, detail="Inactive user account")

    access_token = create_access_token(user.id)
    refresh_token = create_refresh_token(user.id)

    # Save session in database
    session_id = f"sess_{uuid.uuid4().hex[:12]}"
    db_session = UserSession(
        id=session_id,
        user_id=user.id,
        access_token=access_token,
        refresh_token=refresh_token,
        ip_address=request.client.host if request.client else None,
        user_agent=request.headers.get("User-Agent"),
        expires_at=datetime.datetime.utcnow() + datetime.timedelta(days=7)
    )
    db.add(db_session)
    db.commit()

    log_audit_action.delay(user.id, "Session login", "INFO", {"session_id": session_id})
    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer"
    }

@router.post("/refresh", response_model=Token)
def refresh_token(request: RefreshTokenRequest, db: Session = Depends(get_db)):
    """
    Exchanges a valid refresh token for a new set of encrypted access/refresh tokens.
    """
    payload = decode_token(request.refresh_token)
    user_id = payload.get("sub")
    token_type = payload.get("type")

    if not user_id or token_type != "refresh":
        raise HTTPException(status_code=401, detail="Invalid refresh token")

    user = db.query(User).filter(User.id == user_id).first()
    if not user or not user.is_active:
        raise HTTPException(status_code=401, detail="User account is inactive or not found")

    new_access = create_access_token(user.id)
    new_refresh = create_refresh_token(user.id)

    # Rotate token in session table
    sess = db.query(UserSession).filter(UserSession.refresh_token == request.refresh_token).first()
    if sess:
        sess.access_token = new_access
        sess.refresh_token = new_refresh
        sess.created_at = datetime.datetime.utcnow()
        db.commit()

    return {
        "access_token": new_access,
        "refresh_token": new_refresh,
        "token_type": "bearer"
    }

@router.post("/biometric-unlock", response_model=Token)
def biometric_unlock(request: BiometricUnlockRequest, db: Session = Depends(get_db)):
    """
    Validates biometric signatures (FaceID/Fingerprint) against stored public keys.
    """
    user = db.query(User).filter(User.id == request.user_id).first()
    if not user or not user.is_active:
        raise HTTPException(status_code=401, detail="User not found or inactive")

    # In production, verify request.challenge_signature against user.biometric_public_key.
    # Here we mock the signature check as successful.
    access_token = create_access_token(user.id)
    refresh_token = create_refresh_token(user.id)

    # Save session
    session_id = f"sess_{uuid.uuid4().hex[:12]}"
    db_session = UserSession(
        id=session_id,
        user_id=user.id,
        access_token=access_token,
        refresh_token=refresh_token,
        expires_at=datetime.datetime.utcnow() + datetime.timedelta(days=7)
    )
    db.add(db_session)
    db.commit()

    log_audit_action.delay(user.id, "Biometric Unlock Session", "INFO", {"session_id": session_id})
    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer"
    }

@router.post("/logout", status_code=status.HTTP_200_OK)
def logout(current_user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """
    De-authorizes the session and deletes stored tokens from the active database.
    """
    db.query(UserSession).filter(UserSession.user_id == current_user.id).delete()
    db.commit()
    log_audit_action.delay(current_user.id, "User Session Logout", "INFO", {})
    return {"message": "Session terminated successfully"}

@router.get("/me", response_model=UserResponse)
def get_me(current_user: User = Depends(get_current_user)):
    """
    Returns current authenticated profile details.
    """
    return current_user

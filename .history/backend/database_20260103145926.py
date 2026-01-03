from passlib.context import CryptContext
from jose import JWTError, jwt
from datetime import datetime, timedelta
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from database import get_db
from models import User

# Clé secrète pour signer les tokens JWT et algorithme utilisé
SECRET_KEY = "votre_cle_secrete_super_longue_et_complexe_12345"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 1440  # Durée de validité du token en minutes (24 heures)

# Objet pour gérer le hachage et la vérification des mots de passe
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

# Sécurité HTTP pour récupérer le token dans les headers Authorization
security = HTTPBearer()


def verify_password(plain_password, hashed_password):
    """
    Vérifie si le mot de passe fourni correspond au hash enregistré.
    plain_password: mot de passe en clair fourni par l'utilisateur
    hashed_password: mot de passe haché stocké dans la base
    """
    return pwd_context.verify(plain_password, hashed_password)


def get_password_hash(password):
    """
    Hache un mot de passe pour le stocker dans la base de données.
    Utilise bcrypt via passlib pour sécuriser le mot de passe.
    """
    return pwd_context.hash(password)


def create_access_token(data: dict):
    """
    Crée un token JWT pour un utilisateur.
    data: dictionnaire contenant les informations à inclure dans le token (ex: {"sub": user_id})
    Retourne un token JWT encodé en string.
    """
    to_encode = data.copy()  # Copier les données pour ne pas modifier l'original
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})  # Ajouter la date d'expiration au token

    # Si sub est un int, le convertir en string pour éviter des problèmes de décodage
    if "sub" in to_encode and isinstance(to_encode["sub"], int):
        to_encode["sub"] = str(to_encode["sub"])
    
    # Générer le token JWT
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    print(f"✅ Token créé pour user_id: {data.get('sub')}")
    return encoded_jwt


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
):
    """
    Récupère l'utilisateur actuellement connecté à partir du token JWT.
    credentials: récupère automatiquement le token depuis le header Authorization
    db: session SQLAlchemy pour interroger la base de données
    """
    # Exception à lever si le token est invalide ou absent
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Non autorisé. Veuillez vous reconnecter.",
        headers={"WWW-Authenticate": "Bearer"},
    )
    
    try:
        # Récupérer le token envoyé dans le header Authorization
        token = credentials.credentials
        print(f"🔍 Token reçu: {token[:30]}...")  # Afficher les premiers caractères du token pour debug
        
        # Décoder le token pour récupérer le payload
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        print(f"📦 Payload décodé: {payload}")
        
        # Récupérer l'identifiant utilisateur "sub" depuis le payload
        user_id_str = payload.get("sub")
        if user_id_str is None:
            print("❌ user_id est None dans le payload")
            raise credentials_exception
        
        # Convertir l'ID utilisateur en int
        try:
            user_id = int(user_id_str)
            print(f"✅ User ID: {user_id}")
        except ValueError:
            print(f"❌ Impossible de convertir '{user_id_str}' en int")
            raise credentials_exception
        
    except JWTError as e:
        print(f"❌ Erreur JWT: {e}")  # Token invalide ou expiré
        raise credentials_exception
    except Exception as e:
        print(f"❌ Erreur inattendue: {e}")  # Toute autre erreur
        raise credentials_exception
    
    # Rechercher l'utilisateur dans la base de données
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        print(f"❌ Utilisateur non trouvé avec id: {user_id}")
        raise credentials_exception
    
    # Utilisateur trouvé et authentifié
    print(f"✅ Utilisateur authentifié: {user.username}")
    return user

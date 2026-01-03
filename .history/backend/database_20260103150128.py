from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker

# URL de connexion à la base de données SQLite
# ./contacts.db signifie que le fichier sera créé dans le même dossier que ce script
SQLALCHEMY_DATABASE_URL = "sqlite:///./contacts.db"

# Créer le moteur SQLAlchemy pour gérer la connexion à la base
# connect_args={"check_same_thread": False} est nécessaire pour SQLite avec FastAPI/SQLAlchemy
engine = create_engine(
    SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False}
)

# Créer une session locale pour interagir avec la base
# autocommit=False : les transactions doivent être explicitement commit
# autoflush=False : les changements ne sont pas automatiquement flush avant les requêtes
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Classe de base pour les modèles SQLAlchemy
Base = declarative_base()

def get_db():
    """
    Générateur pour récupérer une session de base de données.
    Utilisé avec Depends dans FastAPI pour obtenir un objet db.
    """
    db = SessionLocal()  # créer une session
    try:
        yield db  # fournir la session à la route FastAPI
    finally:
        db.close()  # s'assurer que la session est fermée après usage

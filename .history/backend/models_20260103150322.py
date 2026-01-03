from sqlalchemy import Column, Integer, String, ForeignKey
from sqlalchemy.orm import relationship
from database import Base
from pydantic import BaseModel
from typing import Optional


# ==================== MODÈLES SQLAlchemy ====================

class User(Base):
    """Représente un utilisateur dans la base de données"""
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)  # ID unique de l'utilisateur
    username = Column(String, unique=True, index=True)  # Nom d'utilisateur unique
    email = Column(String, unique=True, index=True)     # Email unique
    hashed_password = Column(String)                    # Mot de passe hashé
    
    # Relation avec les contacts de l'utilisateur
    # Cascade "all, delete-orphan" : supprime tous les contacts si l'utilisateur est supprimé
    persons = relationship("Person", back_populates="owner", cascade="all, delete-orphan")


class Person(Base):
    """Représente un contact lié à un utilisateur"""
    __tablename__ = "persons"
    
    id = Column(Integer, primary_key=True, index=True)  # ID unique du contact
    nom = Column(String, index=True)                   # Nom du contact
    prenom = Column(String, index=True)                # Prénom du contact
    telephone = Column(String, index=True)            # Numéro de téléphone
    user_id = Column(Integer, ForeignKey("users.id"))  # Référence à l'utilisateur propriétaire
    
    # Relation inverse vers l'utilisateur
    owner = relationship("User", back_populates="persons")


# ==================== MODÈLES Pydantic ====================

# ---------- User Schemas ----------

class UserCreate(BaseModel):
    """Données requises pour créer un utilisateur"""
    username: str
    email: str
    password: str


class UserLogin(BaseModel):
    """Données requises pour se connecter"""
    username: str
    password: str


class UserResponse(BaseModel):
    """Données renvoyées pour un utilisateur"""
    id: int
    username: str
    email: str
    
    class Config:
        # Permet de convertir les objets SQLAlchemy en Pydantic
        from_attributes = True


# ---------- Person Schemas ----------

class PersonCreate(BaseModel):
    """Données requises pour créer un contact"""
    nom: str
    prenom: str
    telephone: str


class PersonUpdate(BaseModel):
    """Données pouvant être mises à jour pour un contact"""
    nom: Optional[str] = None
    prenom: Optional[str] = None
    telephone: Optional[str] = None


class PersonResponse(BaseModel):
    """Données renvoyées pour un contact"""
    id: int
    nom: str
    prenom: str
    telephone: str
    user_id: int
    
    class Config:
        # Permet de convertir les objets SQLAlchemy en Pydantic
        from_attributes = True


# ---------- Token Schema ----------

class Token(BaseModel):
    """Format du token JWT renvoyé lors de l'authentification"""
    access_token: str
    token_type: str
    user: UserResponse

from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sqlalchemy import create_engine, Column, Integer, String, Float, ForeignKey, Text
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, Session, relationship
from typing import Optional, List
from datetime import datetime

# ==========================================
# 1. CONFIGURACIÓN DE BASE DE DATOS
# ==========================================
# Ajusta si tu usuario/contraseña de XAMPP son diferentes
SQLALCHEMY_DATABASE_URL = "mysql+pymysql://root:@localhost/redfit"

engine = create_engine(SQLALCHEMY_DATABASE_URL)
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()

# ==========================================
# 2. MODELOS DE TABLAS (SQLAlchemy)
# ==========================================

class Cliente(Base):
    __tablename__ = "clientes" 
    id_cli = Column(Integer, primary_key=True, index=True)
    nom_usr = Column(String(255))
    mail = Column(String(255), unique=True, index=True)
    password = Column(String(255))
    dir_usr = Column(String(255), nullable=True)
    edad = Column(Integer, nullable=True)
    peso = Column(Float, nullable=True)
    altura = Column(Float, nullable=True)
    img = Column(String(255), nullable=True)
    
    # Llaves foráneas lógicas
    id_obj = Column(Integer, nullable=True)
    id_usr = Column(Integer, nullable=True) # ID del Médico asignado
    
    estatus = Column(Integer, default=1)

class Objetivo(Base):
    __tablename__ = "objetivos"
    id_obj = Column(Integer, primary_key=True, index=True)
    nom_obj = Column(String(255))
    desc_obj = Column(String(255))
    estatus = Column(Integer)

class Receta(Base):
    __tablename__ = "recetas"
    id_receta = Column(Integer, primary_key=True, index=True)
    nombre = Column(String(255))
    ingredientes = Column(Text)
    descripcion = Column(Text)
    calorias = Column(Integer)
    # img = Column(String(255)) # Descomentar si agregas columna imagen en BD

class PlanSemanal(Base):
    __tablename__ = "plan_semanal"
    id_plan = Column(Integer, primary_key=True, index=True)
    id_cliente = Column(Integer, ForeignKey("clientes.id_cli"))
    id_receta = Column(Integer, ForeignKey("recetas.id_receta"))
    dia_semana = Column(String(50)) 
    tipo_comida = Column(String(50)) 
    
    # Relación para hacer JOIN automático
    receta = relationship("Receta")

class Mensaje(Base):
    __tablename__ = "mensajes"
    id_mensaje = Column(Integer, primary_key=True, index=True)
    id_remitente = Column(Integer)
    id_destinatario = Column(Integer)
    contenido = Column(Text)
    fecha = Column(String(50)) # Guardamos fecha como String para simpleza
    es_medico = Column(Integer) # 0 = Cliente, 1 = Médico

# ==========================================
# 3. ESQUEMAS DE DATOS (Pydantic)
# ==========================================

# --- CLIENTES ---
class ClienteCreate(BaseModel):
    nom_usr: str
    mail: str
    password: str
    edad: Optional[int] = 0
    peso: Optional[float] = 0.0
    altura: Optional[float] = 0.0

class ClienteLogin(BaseModel):
    mail: str
    password: str

class ClienteResponse(BaseModel):
    id_cli: int
    nom_usr: str
    mail: str
    estatus: int
    class Config: from_attributes = True

class ClienteUpdate(BaseModel):
    id_obj: Optional[int] = None
    peso: Optional[float] = None
    altura: Optional[float] = None
    edad: Optional[int] = None

# --- OBJETIVOS ---
class ObjetivoResponse(BaseModel):
    id_obj: int
    nom_obj: str
    desc_obj: str
    class Config: from_attributes = True

# --- MENÚ ---
class MenuResponse(BaseModel):
    id_plan: int
    dia: str
    tipo: str
    nombre_receta: str
    calorias: int
    descripcion: str
    ingredientes: Optional[str] = "No especificados" # Nuevo campo
    class Config: from_attributes = True

# --- CHAT ---
class MensajeCreate(BaseModel):
    id_remitente: int
    id_destinatario: int
    contenido: str
    es_medico: int

class MensajeResponse(BaseModel):
    id_mensaje: int
    id_remitente: int
    contenido: str
    es_medico: int
    fecha: str
    class Config: from_attributes = True

# ==========================================
# 4. API Y ENDPOINTS
# ==========================================

# Crear tablas si no existen (útil para la tabla mensajes)
Base.metadata.create_all(bind=engine)

app = FastAPI(title="RedFit API Completa")

# Configurar CORS para permitir conexión desde Flutter/Web
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def home():
    return {"mensaje": "API RedFit funcionando correctamente 🚀"}

# --------------------------
# AUTH & USUARIOS
# --------------------------
@app.post("/register", response_model=ClienteResponse)
def registrar_cliente(cliente: ClienteCreate, db: Session = Depends(get_db)):
    # Validar si correo existe
    existe = db.query(Cliente).filter(Cliente.mail == cliente.mail).first()
    if existe:
        raise HTTPException(status_code=400, detail="El correo ya está registrado")
    
    # Crear usuario nuevo
    nuevo = Cliente(
        nom_usr=cliente.nom_usr,
        mail=cliente.mail,
        password=cliente.password,
        dir_usr="", # Valor por defecto
        estatus=1,
        edad=cliente.edad,
        peso=cliente.peso,
        altura=cliente.altura,
        id_obj=1, # Objetivo por defecto
        id_usr=2  # ASIGNADO AL MÉDICO CON ID 2 (ASAEL)
    )
    
    db.add(nuevo)
    db.commit()
    db.refresh(nuevo)
    return nuevo

@app.post("/login")
def login(datos: ClienteLogin, db: Session = Depends(get_db)):
    usr = db.query(Cliente).filter(Cliente.mail == datos.mail).first()
    if not usr:
        raise HTTPException(status_code=404, detail="Usuario no encontrado")
    if usr.password != datos.password:
        raise HTTPException(status_code=401, detail="Contraseña incorrecta")
    
    return {
        "mensaje": "Login exitoso",
        "id_cli": usr.id_cli,
        "nombre": usr.nom_usr,
        "email": usr.mail
    }

@app.put("/cliente/{id_cli}")
def update_cliente(id_cli: int, d: ClienteUpdate, db: Session = Depends(get_db)):
    c = db.query(Cliente).filter(Cliente.id_cli == id_cli).first()
    if not c: raise HTTPException(404, detail="Cliente no encontrado")
    
    if d.id_obj is not None: c.id_obj = d.id_obj
    if d.peso is not None: c.peso = d.peso
    if d.altura is not None: c.altura = d.altura
    if d.edad is not None: c.edad = d.edad
    
    db.commit()
    return {"mensaje": "Datos actualizados correctamente"}

# --------------------------
# OBJETIVOS
# --------------------------
@app.get("/objetivos", response_model=List[ObjetivoResponse])
def get_objetivos(db: Session = Depends(get_db)):
    return db.query(Objetivo).filter(Objetivo.estatus == 1).all()

# --------------------------
# MENÚ Y RECETAS
# --------------------------
@app.get("/menu/{id_cliente}", response_model=List[MenuResponse])
def get_menu_cliente(id_cliente: int, db: Session = Depends(get_db)):
    # Join entre PlanSemanal y Receta
    planes = db.query(PlanSemanal).join(Receta).filter(PlanSemanal.id_cliente == id_cliente).all()
    
    resultados = []
    for plan in planes:
        resultados.append({
            "id_plan": plan.id_plan,
            "dia": plan.dia_semana,
            "tipo": plan.tipo_comida,
            "nombre_receta": plan.receta.nombre,
            "calorias": plan.receta.calorias,
            "descripcion": plan.receta.descripcion,
            "ingredientes": plan.receta.ingredientes
        })
    return resultados

# --------------------------
# CHAT
# --------------------------
@app.post("/enviar_mensaje", response_model=MensajeResponse)
def enviar_mensaje(msg: MensajeCreate, db: Session = Depends(get_db)):
    nuevo_msg = Mensaje(
        id_remitente=msg.id_remitente,
        id_destinatario=msg.id_destinatario,
        contenido=msg.contenido,
        es_medico=msg.es_medico,
        fecha=str(datetime.now()) # Guardamos fecha y hora como texto
    )
    db.add(nuevo_msg)
    db.commit()
    db.refresh(nuevo_msg)
    return nuevo_msg

@app.get("/chat/{id_cliente}/{id_medico}", response_model=List[MensajeResponse])
def obtener_chat(id_cliente: int, id_medico: int, db: Session = Depends(get_db)):
    # Busca mensajes entre Cliente X y Medico Y (en ambas direcciones)
    mensajes = db.query(Mensaje).filter(
        ((Mensaje.id_remitente == id_cliente) & (Mensaje.id_destinatario == id_medico)) |
        ((Mensaje.id_remitente == id_medico) & (Mensaje.id_destinatario == id_cliente))
    ).order_by(Mensaje.id_mensaje.asc()).all()
    
    return mensajes
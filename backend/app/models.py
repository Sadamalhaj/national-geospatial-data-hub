# backend/app/models.py (simplified excerpts)
import datetime
from sqlalchemy import Column, String, Boolean, DateTime, JSON, ForeignKey, Integer, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from geoalchemy2 import Geometry

from app.db import Base
import uuid

def gen_uuid():
    return str(uuid.uuid4())

class User(Base):
    __tablename__ = "users"
    id = Column(UUID(as_uuid=True), primary_key=True, default=gen_uuid)
    username = Column(String, unique=True, nullable=False)
    email = Column(String, unique=True, nullable=False)
    hashed_password = Column(String, nullable=False)
    full_name = Column(String)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

class License(Base):
    __tablename__ = "licenses"
    id = Column(UUID(as_uuid=True), primary_key=True, default=gen_uuid)
    name = Column(String)
    url = Column(String)
    can_cache = Column(Boolean, default=False)
    can_store = Column(Boolean, default=False)

class DataSource(Base):
    __tablename__ = "data_sources"
    id = Column(UUID(as_uuid=True), primary_key=True, default=gen_uuid)
    name_en = Column(String, nullable=False)
    name_ar = Column(String)
    owner = Column(String)
    api_url = Column(String)
    wms_url = Column(String)
    wfs_url = Column(String)
    stac_url = Column(String)
    coverage = Column(Geometry('MULTIPOLYGON'))
    crs = Column(String)
    license_id = Column(UUID(as_uuid=True), ForeignKey('licenses.id'))
    metadata = Column(JSON)
    created_at = Column(DateTime, default=datetime.datetime.utcnow)

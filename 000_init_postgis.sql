-- 000_init_postgis.sql
-- Enable PostGIS and create essential tables for National Geospatial Data Hub (Phase 1)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS postgis_topology;

-- Users & auth
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  username TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  hashed_password TEXT NOT NULL,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE roles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  description TEXT
);

CREATE TABLE user_roles (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
  PRIMARY KEY (user_id, role_id)
);

CREATE TABLE permissions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  description TEXT
);

CREATE TABLE role_permissions (
  role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
  permission_id UUID REFERENCES permissions(id) ON DELETE CASCADE,
  PRIMARY KEY (role_id, permission_id)
);

-- Licenses
CREATE TABLE licenses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT,
  short_name TEXT,
  url TEXT,
  can_cache BOOLEAN DEFAULT FALSE,
  can_store BOOLEAN DEFAULT FALSE,
  can_export BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Data sources registry
CREATE TABLE data_sources (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name_en TEXT NOT NULL,
  name_ar TEXT,
  owner TEXT,
  publisher TEXT,
  original_url TEXT,
  api_url TEXT,
  wms_url TEXT,
  wmts_url TEXT,
  wfs_url TEXT,
  rest_url TEXT,
  stac_url TEXT,
  data_type TEXT,
  coverage GEOMETRY, -- polygon / multipolygon of coverage
  start_date DATE,
  end_date DATE,
  spatial_resolution TEXT,
  temporal_resolution TEXT,
  crs TEXT,
  license_id UUID REFERENCES licenses(id),
  copyright TEXT,
  attribution TEXT,
  restrictions TEXT,
  last_updated_at TIMESTAMPTZ,
  last_checked_at TIMESTAMPTZ,
  confidence INTEGER DEFAULT 0,
  connection_status TEXT,
  access_method TEXT,
  allow_view BOOLEAN DEFAULT FALSE,
  allow_download BOOLEAN DEFAULT FALSE,
  allow_store BOOLEAN DEFAULT FALSE,
  allow_export BOOLEAN DEFAULT FALSE,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_data_sources_coverage ON data_sources USING GIST (coverage);

-- Layers
CREATE TABLE data_layers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  category TEXT,
  source_id UUID REFERENCES data_sources(id) ON DELETE SET NULL,
  source_layer_name TEXT, -- e.g., WMS layer name or table name
  data_date DATE,
  resolution TEXT,
  crs TEXT,
  license_id UUID REFERENCES licenses(id),
  confidence INTEGER DEFAULT 0,
  visibility BOOLEAN DEFAULT TRUE,
  opacity NUMERIC DEFAULT 1.0,
  legend JSONB,
  metadata JSONB,
  geom_type TEXT, -- POINT / LINESTRING / POLYGON / RASTER
  bbox GEOMETRY, -- bounding box (polygon)
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_data_layers_bbox ON data_layers USING GIST (bbox);

-- Uploaded files registry
CREATE TABLE uploaded_files (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  file_name TEXT,
  file_path TEXT,
  file_type TEXT,
  size_bytes BIGINT,
  detected_crs TEXT,
  bbox GEOMETRY,
  metadata JSONB,
  license_id UUID REFERENCES licenses(id),
  source_id UUID REFERENCES data_sources(id),
  uploaded_by UUID REFERENCES users(id),
  uploaded_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX idx_uploaded_files_bbox ON uploaded_files USING GIST (bbox);

-- Projects
CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  owner_id UUID REFERENCES users(id),
  aoi GEOMETRY, -- AOI polygon/multipolygon
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Processing History / Provenance
CREATE TABLE processing_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  object_type TEXT NOT NULL, -- 'layer','dataset','derived_layer'
  object_id UUID,
  operation TEXT,
  parameters JSONB,
  performed_by UUID REFERENCES users(id),
  performed_at TIMESTAMPTZ DEFAULT now(),
  notes TEXT
);

-- Update logs (scheduler)
CREATE TABLE update_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  source_id UUID REFERENCES data_sources(id),
  action TEXT,
  status TEXT,
  etag TEXT,
  version TEXT,
  last_modified TIMESTAMPTZ,
  checked_at TIMESTAMPTZ DEFAULT now(),
  error TEXT
);

-- Source conflicts
CREATE TABLE source_conflicts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  layer_a UUID REFERENCES data_layers(id),
  layer_b UUID REFERENCES data_layers(id),
  conflict_summary JSONB,
  detected_at TIMESTAMPTZ DEFAULT now(),
  resolved BOOLEAN DEFAULT FALSE,
  resolution_notes TEXT
);

-- Field measurements
CREATE TABLE field_measurements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  project_id UUID REFERENCES projects(id),
  geom GEOMETRY, -- point
  measurement_type TEXT,
  numeric_value NUMERIC,
  units TEXT,
  sample_id TEXT,
  photo_path TEXT,
  observer TEXT,
  observed_at TIMESTAMPTZ,
  notes TEXT,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Reports
CREATE TABLE reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT,
  project_id UUID REFERENCES projects(id),
  created_by UUID REFERENCES users(id),
  content JSONB,
  generated_at TIMESTAMPTZ DEFAULT now()
);

-- Analysis runs
CREATE TABLE analysis_runs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  analysis_type TEXT,
  parameters JSONB,
  result_layer_id UUID REFERENCES data_layers(id),
  status TEXT,
  started_at TIMESTAMPTZ DEFAULT now(),
  finished_at TIMESTAMPTZ
);

-- Source access logs
CREATE TABLE source_access_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  source_id UUID REFERENCES data_sources(id),
  action TEXT,
  timestamp TIMESTAMPTZ DEFAULT now(),
  details JSONB
);

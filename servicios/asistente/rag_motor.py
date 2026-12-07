"""Motor de Recuperación RAG real sobre los documentos Markdown de `corpus/`.

Parte cada documento por secciones `## Título`, vectoriza una vez en memoria (TF-IDF)
y recupera los fragmentos más relevantes por similitud coseno.
"""

from __future__ import annotations

import os
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity


def _normalizar(texto: str) -> str:
    s = (texto or "").lower()
    for a, b in (("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u")):
        s = s.replace(a, b)
    return s


@dataclass(frozen=True)
class ChunkCorpus:
    archivo: str
    documento: str
    fuente: str
    seccion: str
    contenido: str

    def texto_indexable(self) -> str:
        return _normalizar(f"{self.documento} {self.seccion} {self.contenido}")

    def to_dict(self, score: float) -> dict:
        return {
            "archivo": self.archivo,
            "documento": self.documento,
            "fuente": self.fuente,
            "seccion": self.seccion,
            "contenido": self.contenido,
            "score": round(float(score), 4),
        }


def _resolver_carpeta_corpus() -> Path:
    env_dir = os.environ.get("CORPUS_DIR")
    if env_dir and Path(env_dir).exists():
        return Path(env_dir)
    local_docker = Path(__file__).resolve().parent / "corpus"
    if local_docker.exists():
        return local_docker
    return Path(__file__).resolve().parents[2] / "corpus"


def _leer_chunks(carpeta: Path) -> list[ChunkCorpus]:
    chunks: list[ChunkCorpus] = []
    if not carpeta.exists():
        return chunks

    for ruta in sorted(carpeta.glob("*.md")):
        if ruta.name.lower() == "fuentes.md":
            continue
        lineas = ruta.read_text(encoding="utf-8").splitlines()
        documento = ruta.stem
        fuente = "ApexAuto AI"
        seccion_actual: str | None = None
        buffer: list[str] = []

        def volcar() -> None:
            if seccion_actual and buffer:
                texto = " ".join(x.strip() for x in buffer if x.strip())
                if texto:
                    chunks.append(
                        ChunkCorpus(
                            archivo=ruta.name,
                            documento=documento,
                            fuente=fuente,
                            seccion=seccion_actual,
                            contenido=texto,
                        )
                    )

        for linea in lineas:
            if linea.startswith("# "):
                documento = linea[2:].strip()
            elif linea.lower().startswith("fuente:"):
                fuente = linea.split(":", 1)[1].strip()
            elif linea.startswith("## "):
                volcar()
                seccion_actual = linea[3:].strip()
                buffer = []
            elif seccion_actual is not None:
                buffer.append(linea)
        volcar()

    return chunks


@lru_cache(maxsize=1)
def _cargar_indice():
    chunks = _leer_chunks(_resolver_carpeta_corpus())
    if not chunks:
        return [], None, None
    vectorizador = TfidfVectorizer(ngram_range=(1, 2), min_df=1, sublinear_tf=True)
    matriz = vectorizador.fit_transform([c.texto_indexable() for c in chunks])
    return chunks, vectorizador, matriz


def contar_chunks() -> int:
    chunks, _, _ = _cargar_indice()
    return len(chunks)


def buscar_en_corpus(consulta: str, *, top_k: int = 2, umbral: float = 0.08) -> list[dict]:
    """Recupera los `top_k` fragmentos más relevantes del corpus documental."""
    chunks, vectorizador, matriz = _cargar_indice()
    if not chunks or vectorizador is None or matriz is None:
        return []

    q_vec = vectorizador.transform([_normalizar(consulta)])
    sims = cosine_similarity(q_vec, matriz)[0]
    pares = sorted(enumerate(sims), key=lambda kv: -kv[1])

    resultados: list[dict] = []
    for idx, score in pares[:top_k]:
        if score >= umbral:
            resultados.append(chunks[idx].to_dict(score))
    return resultados

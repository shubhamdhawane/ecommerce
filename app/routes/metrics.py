"""
metrics.py - GET /metrics endpoint
Exposes Prometheus metrics for scraping by Prometheus server
"""

from flask import Blueprint, Response
from prometheus_client import generate_latest, CONTENT_TYPE_LATEST

metrics_bp = Blueprint('metrics', __name__)


@metrics_bp.route('/metrics', methods=['GET'])
def metrics():
    """
    Expose all collected Prometheus metrics.
    Prometheus server scrapes this endpoint at regular intervals.
    """
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

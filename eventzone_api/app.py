from flask import Flask, request, jsonify, send_file
import mysql.connector
import io
from config import db_config

import random, string, smtplib
from email.message import EmailMessage

from itsdangerous import URLSafeTimedSerializer, SignatureExpired, BadSignature

import qrcode
import base64
import json
from ecdsa import SigningKey, NIST256p, VerifyingKey, NIST256p, BadSignatureError

from uuid import uuid4
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt

from zoneinfo import ZoneInfo  # desde Python 3.9+
import os

from cryptography.hazmat.primitives.asymmetric import ec
from cryptography.hazmat.primitives import serialization, hashes
from cryptography.hazmat.primitives.kdf.hkdf import HKDF
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

app = Flask(__name__)

# Crear conexión BD
def get_db_connection():
    conn = mysql.connector.connect(
        host=db_config['host'],
        user=db_config['user'],
        password=db_config['password'],
        database=db_config['database']
    )
    return conn

# Registrar usuario
@app.route('/registrar_usuario', methods=['POST'])
def registrar_usuario():
    data = request.get_json()
    correo = data['correo']
    nombre = data['nombre']
    apellidoP = data['apellidoP']
    apellidoM = data['apellidoM']
    contrasena_plana = data['contrasena']

    rol = 1

    # Hashear la contraseña
    salt = bcrypt.gensalt()
    contrasena_hashed = bcrypt.hashpw(contrasena_plana.encode('utf-8'), salt)

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute("INSERT INTO usuarios (correo, contrasena, nombre, apellidoP, apellidoM, rol) VALUES (%s, %s,%s, %s,%s, %s)", 
                       (correo, contrasena_hashed, nombre, apellidoP, apellidoM, rol))
        conn.commit()
        return jsonify({'mensaje': 'Usuario registrado correctamente'}), 201
    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400
    finally:
        cursor.close()
        conn.close()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)

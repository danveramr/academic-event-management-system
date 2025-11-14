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
    rol = data['rol']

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


def generar_token(cantidad=6):
    caracteres = string.ascii_uppercase + string.digits
    return ''.join(random.choices(caracteres, k=cantidad))

@app.route('/enviar_token', methods=['POST'])
def enviar_token():
    data = request.get_json()
    correo_destino = data.get('correo')

    remitente = 'moxxtoken@gmail.com'
    contrasena = 'uwiu eetf pchq sstu'

    if not correo_destino:
        return jsonify({'error': 'Falta el correo'}), 400

    token = generar_token()
    ahora = datetime.now()
    expiracion = ahora + timedelta(minutes=15)

    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        # Guardar token en BD
        cursor.execute("""
            INSERT INTO verificacion_tokens (correo, token, fecha_generacion, expira_en)
            VALUES (%s, %s, %s, %s)
        """, (correo_destino, token, ahora, expiracion,))
        conn.commit()

        # Enviar correo
        mensaje = EmailMessage()
        mensaje['Subject'] = 'Tu código de autenticación'
        mensaje['From'] = remitente
        mensaje['To'] = correo_destino
        mensaje.set_content(f'Tu token de autenticación es: {token}')

        with smtplib.SMTP('smtp.gmail.com', 587) as smtp:
            smtp.starttls()
            smtp.login(remitente, contrasena)
            smtp.send_message(mensaje)

        print("Correo enviado correctamente")
        return jsonify({'mensaje': 'Token enviado correctamente'}), 200

    except smtplib.SMTPAuthenticationError as e:
        print(f"Error de autenticación SMTP: {e}")
        return jsonify({'error': 'Error de autenticación SMTP'}), 500

    except Exception as e:
        print(f"Error al generar token: {e}")
        return jsonify({'error': 'Error interno al generar token'}), 500

    finally:
        cursor.close()
        conn.close()

@app.route('/validar_token', methods=['POST'])
def validar_token():
    data = request.get_json()
    correo = data.get('correo')
    token = data.get('token')

    if not correo or not token:
        return jsonify({'error': 'Faltan datos'}), 400

    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT * FROM verificacion_tokens
            WHERE correo = %s AND token = %s AND usado = 0
        """, (correo, token))
        resultado = cursor.fetchone()

        if not resultado:
            return jsonify({'error': 'Token inválido o ya usado'}), 404

        if datetime.now() > resultado['expira_en']:
            return jsonify({'error': 'Token expirado'}), 410

        # Marcar token como usado
        cursor.execute("""
            UPDATE verificacion_tokens
            SET usado = 1
            WHERE id = %s
        """, (resultado['id'],))
        conn.commit()

        return jsonify({'mensaje': 'Token válido'}), 200

    except Exception as e:
        print(f"Error al validar token: {e}")
        return jsonify({'error': 'Error interno al validar token'}), 500

    finally:
        cursor.close()
        conn.close()

SECRET_KEY = 'clave_secreta_smtp'

@app.route('/login', methods=['POST'])
def login():
    data = request.get_json()
    correo = data['correo']
    contrasena_ingresada = data['contrasena']

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        # Buscar usuario y su contraseña y rol en una sola consulta
        cursor.execute("SELECT id, contrasena, rol FROM usuarios WHERE correo = %s", (correo,))
        result = cursor.fetchone()

        if result is None:
            return jsonify({'mensaje': 'Correo no registrado'}), 404

        hash_guardado = result['contrasena']

        # Verificar contraseña con bcrypt
        if not bcrypt.checkpw(contrasena_ingresada.encode('utf-8'), hash_guardado.encode('utf-8')):
            return jsonify({'mensaje': 'Contraseña incorrecta'}), 401

        # Si todo es válido, generar token JWT
        payload = {
            'usuario_id': result['id'],
            'rol': result['rol'],
            'exp': datetime.now(timezone.utc) + timedelta(hours=1)
        }

        token = jwt.encode(payload, SECRET_KEY, algorithm='HS256')

        return jsonify({
            'mensaje': 'Inicio de sesión exitoso',
            'token': token,
            'rol': result['rol']
        }), 200

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400

    finally:
        cursor.close()
        conn.close()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)

from pathlib import Path
from flask import Flask, Response, request, jsonify, send_file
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

from datetime import timedelta

from functools import wraps

def token_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        token = None

        if 'Authorization' in request.headers:
            token = request.headers['Authorization'].split(" ")[1]

        if not token:
            return jsonify({'mensaje': 'Token faltante'}), 401

        try:
            data = jwt.decode(token, SECRET_KEY, algorithms=['HS256'])
            current_user_id = data['usuario_id']
        except:
            return jsonify({'mensaje': 'Token inválido'}), 401

        return f(current_user_id, *args, **kwargs)
    return decorated


def format_time(value):
    if value is None:
        return None

    # datetime.time
    if hasattr(value, "strftime"):
        return value.strftime('%H:%M:%S')

    # datetime.timedelta
    if isinstance(value, timedelta):
        total_seconds = int(value.total_seconds())
        hours = (total_seconds // 3600) % 24
        minutes = (total_seconds % 3600) // 60
        seconds = total_seconds % 60
        return f"{hours:02d}:{minutes:02d}:{seconds:02d}"

    return str(value)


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
    boleta = data['boleta']

    # Hashear la contraseña
    salt = bcrypt.gensalt()
    contrasena_hashed = bcrypt.hashpw(contrasena_plana.encode('utf-8'), salt)

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute("INSERT INTO usuarios (correo, contrasena, nombre, apellidoP, apellidoM, boleta, rol) VALUES (%s, %s,%s, %s,%s, %s, %s)", 
                       (correo, contrasena_hashed, nombre, apellidoP, apellidoM, boleta, rol))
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
    tipo = data.get('tipo')

    remitente = 'moxxtoken@gmail.com'
    contrasena = 'uwiu eetf pchq sstu'

    if not correo_destino:
        return jsonify({'error': 'Falta el correo'}), 400

    token = generar_token()
    ahora = datetime.now()
    expiracion = ahora + timedelta(minutes=15)

    if tipo == 'recuperacion':
        tipo_maped = 'reset_password'
    else:
            tipo_maped = 'registro'


    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        # Guardar token en BD
        cursor.execute("""
            INSERT INTO verificacion_tokens (correo, token, fecha_generacion, expira_en, tipo)
            VALUES (%s, %s, %s, %s, %s)
        """, (correo_destino, token, ahora, expiracion, tipo_maped,))
        conn.commit()

        # Enviar correo
        mensaje = EmailMessage()
        mensaje['Subject'] = 'Tu código de autenticación'
        mensaje['From'] = remitente
        mensaje['To'] = correo_destino
        mensaje.set_content(
            f"Token de {tipo}\n\nTu token de autenticación es: {token}\n\n"
            "Este token es confidencial y tiene un tiempo limitado de validez."
        )

        # Versión HTML
        mensaje.add_alternative(
            f"""<!DOCTYPE html>
        <html>
        <body style="margin:0; padding:0;">
            <div style="
                max-width:500px;
                margin:0 auto;
                padding:24px;
                text-align:center;
                font-family: Arial, Helvetica, sans-serif;
                border-radius:8px;
            ">

            <h3 style="margin:0 0 12px 0;">
                <strong>Token de {tipo}</strong>
            </h3>

            <img src="cid:logo" style="width:180px; margin-bottom:16px;" />

            <p style="font-size:15px; margin:8px 0;">
                Tu token de autenticación es:
            </p>

            <p style="
                font-size:22px;
                font-weight:bold;
                letter-spacing:3px;
                margin:12px 0;
                ">
                {token}
            </p>

            <p style="font-size:12px; color:#555;">
                Este token es confidencial y tiene un tiempo limitado de validez.
            </p>

            </div>
        </body>
        </html>""",
            subtype="html"
        )
        logo_path = Path(r"C:\Users\danyr\Desktop\Proyecto_Final_DAMN\event_zone\assets\images\Logo2.png")

        with open(logo_path, "rb") as img:
            mensaje.get_payload()[1].add_related(
                img.read(),
                maintype="image",
                subtype="png",
                cid="logo"
            )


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

        # 🔹 CASO 1: REGISTRO
        if resultado['tipo'] == 'registro':
            cursor.execute("""
                UPDATE verificacion_tokens
                SET usado = 1
                WHERE id = %s
            """, (resultado['id'],))
            conn.commit()

            return jsonify({'mensaje': 'Cuenta verificada'}), 200

        # 🔹 CASO 2: RESET PASSWORD
        if resultado['tipo'] == 'reset_password':

            cursor.execute("""
                UPDATE verificacion_tokens
                SET usado = 1
                WHERE id = %s
            """, (resultado['id'],))
            conn.commit()

            payload = {
                'correo': correo,
                'token_id': resultado['id'],
                'type': 'password_reset',
                'exp': datetime.now(timezone.utc) + timedelta(minutes=10)
            }

            reset_jwt = jwt.encode(payload, SECRET_KEY, algorithm='HS256')

            return jsonify({
                'reset_token': reset_jwt
            }), 200

        return jsonify({'error': 'Tipo de token inválido'}), 400

    except Exception as e:
        print(f"Error al validar token: {e}")
        return jsonify({'error': 'Error interno'}), 500

    finally:
        cursor.close()
        conn.close()

@app.route('/reset_password', methods=['POST'])
def reset_password():
    auth_header = request.headers.get('Authorization')

    if not auth_header:
        return jsonify({'error': 'Token requerido'}), 401

    token = auth_header.split(" ")[1]

    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=['HS256'])

        if payload.get('type') != 'password_reset':
            return jsonify({'error': 'Token inválido'}), 401

        new_password = request.json.get('new_password')
        if not new_password:
            return jsonify({'error': 'Contraseña requerida'}), 400
        
        salt = bcrypt.gensalt()
        new_password_hashed = bcrypt.hashpw(
            new_password.encode('utf-8'),
            salt
        ).decode('utf-8')


        conn = get_db_connection()
        cursor = conn.cursor()

        # 🔹 Cambiar contraseña
        cursor.execute("""
            UPDATE usuarios SET contrasena = %s WHERE correo = %s
        """, (new_password_hashed, payload['correo']))

        # 🔹 Marcar token como usado
        #cursor.execute("""
         #   UPDATE verificacion_tokens SET usado = 1 WHERE id = %s
        #""", (payload['token_id'],))

        conn.commit()

        return jsonify({'mensaje': 'Contraseña actualizada'}), 200

    except jwt.ExpiredSignatureError:
        return jsonify({'error': 'Token expirado'}), 401
    except jwt.InvalidTokenError:
        return jsonify({'error': 'Token inválido'}), 401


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

@app.route('/showEvents', methods=['GET', 'POST'])
@token_required
def show_events(usuario_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)  # devuelve filas como dict
        cursor.execute("""
            SELECT 
                e.id_evento,
                e.nombre,
                e.descripcion,
                e.categoria,
                e.fecha,
                e.hora,
                e.lugar,
                e.id_organizador
            FROM eventos e
            LEFT JOIN inscripciones_evento r
                ON e.id_evento = r.evento_id
                AND r.usuario_id = %s
            WHERE r.evento_id IS NULL
            AND e.estado = 'activo'  -- 👈 solo eventos activos
            ORDER BY e.fecha, e.hora;
        """, (usuario_id,))
        rows = cursor.fetchall()

        if not rows:
            return jsonify({'events': [], 'message': 'No se encontraron eventos'}), 204

        # rows ya es serializable (si fecha/hora son date/time, conviértelos a str)
        events = []
        for r in rows:
            events.append({
                'id_evento': r['id_evento'],
                'nombre': r['nombre'],
                'descripcion': r['descripcion'],
                'categoria': r['categoria'],
                'fecha': r['fecha'].isoformat() if r['fecha'] is not None else None,
                'hora': format_time(r['hora']),
                'lugar': r['lugar'],
                'id_organizador': r['id_organizador'],
            })


        return jsonify({'events': events}), 200

    except Exception as e:
        print(f"Error: {e}")
        return jsonify({'error': 'Error interno'}), 500

    finally:
        try:
            cursor.close()
            conn.close()
        except:
            pass

@app.route('/infoProfile', methods=['GET'])
@token_required
def info_profile(usuario_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        cursor.execute("""
            SELECT nombre, apellidoP, apellidoM, boleta
            FROM usuarios
            WHERE id = %s
        """, (usuario_id,))

        user = cursor.fetchone()

        if not user:
            return jsonify({'mensaje': 'Usuario no encontrado'}), 404

        return jsonify(user), 200

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400

    finally:
        cursor.close()
        conn.close()

@app.route('/userInterests', methods=['GET'])
@token_required
def user_interests(current_user):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        query = """
            SELECT i.id, i.nombre
            FROM usuarios_intereses ui
            INNER JOIN intereses i ON ui.interes_id = i.id
            WHERE ui.usuario_id = %s
        """
        cursor.execute(query, (current_user,))
        intereses = cursor.fetchall()

        return jsonify(intereses), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500

    finally:
        cursor.close()
        conn.close()

@app.route('/userInterests/<int:interes_id>', methods=['DELETE'])
@token_required
def delete_user_interest(usuario_id, interes_id):
    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute("""
            DELETE FROM usuarios_intereses
            WHERE usuario_id = %s AND interes_id = %s
        """, (usuario_id, interes_id))

        conn.commit()

        if cursor.rowcount == 0:
            return jsonify({'mensaje': 'Interés no encontrado'}), 404

        return jsonify({'mensaje': 'Interés eliminado correctamente'}), 200

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400

    finally:
        cursor.close()
        conn.close()

@app.route('/userInterests', methods=['POST'])
@token_required
def add_user_interests(usuario_id):
    data = request.get_json()
    interests = data.get('interests', [])

    if not interests:
        return jsonify({'mensaje': 'Sin intereses'}), 200

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        for interes_id in interests:
            # Evitar duplicados
            cursor.execute("""
                SELECT 1 FROM usuarios_intereses
                WHERE usuario_id = %s AND interes_id = %s
            """, (usuario_id, interes_id))

            if cursor.fetchone() is None:
                cursor.execute("""
                    INSERT INTO usuarios_intereses (usuario_id, interes_id)
                    VALUES (%s, %s)
                """, (usuario_id, interes_id))

        conn.commit()
        return jsonify({'mensaje': 'Intereses insertados'}), 200

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400
    finally:
        cursor.close()
        conn.close()


@app.route('/updateProfile', methods=['PUT'])
@token_required
def update_profile(usuario_id):
    data = request.get_json()

    allowed_fields = ['nombre', 'apellidoP', 'apellidoM', 'boleta']
    fields = []
    values = []

    for field in allowed_fields:
        if field in data:
            fields.append(f"{field} = %s")
            values.append(data[field])

    if not fields:
        return jsonify({'mensaje': 'No hay cambios'}), 400

    # append user id to bind params
    values.append(usuario_id)

    query = f"""
        UPDATE usuarios
        SET {', '.join(fields)}
        WHERE id = %s
    """

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        cursor.execute(query, values)
        conn.commit()

        # return the updated profile fields so client can update UI
        cursor.execute(
            "SELECT nombre, apellidoP, apellidoM, boleta FROM usuarios WHERE id = %s",
            (usuario_id,)
        )
        user = cursor.fetchone()

        return jsonify(user), 200
    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400
    finally:
        cursor.close()
        conn.close()



#Registro de evento y generacion de notificacion
@app.route('/generateNotification', methods=['POST'])
@token_required
def generateNotification(usuario_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    data = request.get_json()
    evento_id = data['id']
    name = data['name']

    title = 'Registro a evento'
    defaultTextDescription = 'Te registraste al evento "'
    notification = defaultTextDescription + name + '"'
    createdAt = datetime.now()

    try:
        cursor.execute("""
            INSERT INTO notificaciones(usuario_id, titulo, descripcion, created_at) 
            VALUES (%s,%s,%s,%s)
        """, (usuario_id,title, notification,createdAt))

        cursor.execute("""
            INSERT INTO inscripciones_evento(usuario_id, evento_id, fecha_registro) 
            VALUES (%s,%s,%s)
        """, (usuario_id,evento_id,createdAt))
        
        conn.commit()

        return jsonify({'mensaje': 'Notificacion generada correctamente'}), 200
    
    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400
    finally:
        cursor.close()
        conn.close()


@app.route('/loadNotifications', methods=['GET'])
@token_required
def loadNotifications(usuario_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT id, titulo, descripcion, created_at
            FROM notificaciones
            WHERE usuario_id = %s
            ORDER BY created_at DESC
        """, (usuario_id,))

        rows = cursor.fetchall()

        notifications = []
        for r in rows:
            notifications.append({
                'id': r['id'],
                'titulo': r['titulo'],
                'descripcion': r['descripcion'],
                'created_at': r['created_at'].isoformat() if r['created_at'] is not None else None,
            })

        return jsonify({'notifications': notifications}), 200

    except Exception as e:
        print(f"Error loading notifications: {e}")
        return jsonify({'error': 'Error interno'}), 500
    finally:
        try:
            cursor.close()
            conn.close()
        except:
            pass

@app.route('/loadEvents', methods=['GET'])
@token_required
def loadEvents(usuario_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT 
                ie.id AS inscripcion_id,
                ie.fecha_registro,
                e.id_evento AS evento_id,
                e.nombre,
                e.descripcion,
                e.fecha,
                e.hora,
                e.lugar
            FROM inscripciones_evento ie
            JOIN eventos e ON ie.evento_id = e.id_evento
            WHERE ie.usuario_id = %s
            AND e.estado = 'activo'  -- 👈 solo eventos activos
            ORDER BY ie.fecha_registro DESC
        """, (usuario_id,))


        rows = cursor.fetchall()

        events = []
        for r in rows:
            events.append({
                'inscripcion_id': r['inscripcion_id'],
                'evento_id': r['evento_id'],
                'nombre': r['nombre'],
                'descripcion': r['descripcion'],
                'fecha_evento': r['fecha'].isoformat() if r['fecha'] else None,
                'hora': format_time(r['hora']),                
                'lugar': r['lugar'],
                'fecha_registro': r['fecha_registro'].isoformat() if r['fecha_registro'] else None,
            })

        return jsonify({'events': events}), 200

    except Exception as e:
        print(f"Error loading events: {e}")
        return jsonify({'error': 'Error interno'}), 500
    finally:
        cursor.close()
        conn.close()

@app.route('/registerImage', methods=['POST'])
@token_required
def registrar_imagen(usuario_id):

    if 'imagen' not in request.files:
        return jsonify({'error': 'No se envió la imagen'}), 400

    imagen = request.files['imagen']
    imagen_bytes = imagen.read()
    mimetype = imagen.mimetype

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute(
            "SELECT id FROM foto_perfil WHERE usuario_id = %s",
            (usuario_id,)
        )
        existe = cursor.fetchone()

        if existe:
            cursor.execute("""
                UPDATE foto_perfil
                SET imagen = %s, mimetype = %s
                WHERE usuario_id = %s
            """, (imagen_bytes, mimetype, usuario_id))
        else:
            cursor.execute("""
                INSERT INTO foto_perfil (usuario_id, imagen, mimetype)
                VALUES (%s, %s, %s)
            """, (usuario_id, imagen_bytes, mimetype))

        conn.commit()
        return jsonify({'mensaje': 'Imagen registrada correctamente'}), 201

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 400

    finally:
        cursor.close()
        conn.close()


@app.route('/getProfileImage', methods=['GET'])
@token_required
def get_profile_image(usuario_id):
    """
    Retorna la imagen del usuario en base64
    """
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    try:
        cursor.execute("SELECT imagen, mimetype FROM foto_perfil WHERE usuario_id = %s", (usuario_id,))
        row = cursor.fetchone()

        if not row or not row['imagen']:
            return jsonify({'mensaje': 'Usuario sin imagen'}), 404

        # Convertir a base64
        imagen_bytes = row['imagen']
        mimetype = row['mimetype']
        imagen_base64 = base64.b64encode(imagen_bytes).decode('utf-8')

        return jsonify({
            'imagen_base64': imagen_base64,
            'mimetype': mimetype
        }), 200

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 500

    finally:
        cursor.close()
        conn.close()


@app.route('/eventImage/<int:evento_id>', methods=['GET'])
def get_event_image(evento_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        # Obtener la última foto del evento (por fecha_subida o id_foto)
        cursor.execute(
            "SELECT imagen, mimetype FROM foto_evento WHERE evento_id = %s ORDER BY fecha_subida DESC LIMIT 1",
            (evento_id,),
        )
        row = cursor.fetchone()

        if not row or not row['imagen']:
            return jsonify({'error': 'Evento sin imagen'}), 404

        # Return raw image bytes to avoid large JSON payloads and connection truncation
        img_bytes = row['imagen']
        mimetype = row['mimetype'] or 'application/octet-stream'

        buf = io.BytesIO(img_bytes)
        # send_file will set proper Content-Type and Content-Length headers
        return send_file(buf, mimetype=mimetype, as_attachment=False)

    except mysql.connector.Error as err:
        return jsonify({'error': str(err)}), 500
    except Exception as e:
        print(f"Error al obtener imagen del evento: {e}")
        return jsonify({'error': 'Error interno'}), 500
    finally:
        cursor.close()
        conn.close()

@app.route('/notifications/unreadCount', methods=['GET'])
@token_required
def unread_notifications_count(usuario_id):
    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute("""
            SELECT COUNT(*) 
            FROM notificaciones
            WHERE usuario_id = %s AND leida = 0
        """, (usuario_id,))

        count = cursor.fetchone()[0]

        return jsonify({'unread': count}), 200

    except Exception as e:
        return jsonify({'error': 'Error obteniendo notificaciones'}), 500
    finally:
        cursor.close()
        conn.close()

@app.route('/notifications/markAsRead', methods=['POST'])
@token_required
def mark_notifications_as_read(usuario_id):
    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute("""
            UPDATE notificaciones
            SET leida = 1
            WHERE usuario_id = %s AND leida = 0
        """, (usuario_id,))

        conn.commit()
        return jsonify({'mensaje': 'Notificaciones marcadas como leídas'}), 200
    finally:
        cursor.close()
        conn.close()


@app.route('/createEvent', methods=['POST'])
@token_required
def create_event(user_id):
    try:
        nombre = request.form.get('nombre')
        descripcion = request.form.get('descripcion')
        categoria = request.form.get('categoria')
        fecha_str = request.form.get('fecha')
        hora_str = request.form.get('hora')
        lugar = request.form.get('lugar')

        # Validación
        if not all([nombre, descripcion, categoria, fecha_str, hora_str, lugar]):
            return jsonify({'error': 'Campos obligatorios faltantes'}), 400

        try:
            fecha = datetime.strptime(fecha_str, '%Y-%m-%d').date()
            hora = datetime.strptime(hora_str, '%H:%M').time()
        except ValueError:
            return jsonify({'error': 'Formato de fecha u hora inválido'}), 400

        conn = get_db_connection()
        cursor = conn.cursor()

        cursor.execute("""
            INSERT INTO eventos (nombre, descripcion, categoria, fecha, hora, lugar, id_organizador)
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, (
            nombre,
            descripcion,
            categoria,
            fecha,
            hora,
            lugar,
            user_id
        ))

        evento_id = cursor.lastrowid

        # Imagen (opcional)
        if 'imagen' in request.files:
            imagen = request.files['imagen']
            imagen_bytes = imagen.read()
            mimetype = imagen.mimetype

            cursor.execute("""
                INSERT INTO foto_evento (evento_id, imagen, mimetype)
                VALUES (%s, %s, %s)
            """, (evento_id, imagen_bytes, mimetype))

        conn.commit()

        return jsonify({
            'id_evento': evento_id,
            'message': 'Evento creado correctamente'
        }), 201

    except Exception as e:
        print(f"Error creando evento: {e}")
        return jsonify({'error': 'Error interno del servidor'}), 500

    finally:
        cursor.close()
        conn.close()

@app.route('/fetchOrganizerEvents', methods=['GET'])
@token_required
def organizer_events(user_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT * FROM eventos WHERE id_organizador = %s AND estado = 'activo'
        """, (user_id,))

        rows = cursor.fetchall()

        events = []
        for r in rows:
            events.append({
                'id_evento': r['id_evento'],
                'nombre': r['nombre'],
                'descripcion': r['descripcion'],
                'categoria': r['categoria'],
                'fecha': r['fecha'].isoformat() if r['fecha'] else None,
                'hora': format_time(r['hora']),
                'lugar': r['lugar'],
                'id_organizador': r['id_organizador'],
            })

        return jsonify({'events': events}), 200

    except Exception as e:
        return jsonify({'error': str(e)}), 500


    except Exception as e:
        print(f"Error creando evento: {e}")
        return jsonify({'error': 'Error interno del servidor'}), 500

    finally:
        cursor.close()
        conn.close()

@app.route('/fetchAssistants', methods=['GET'])
@token_required
def fetch_assistants(user_id):
    try:
        event_id = request.args.get('event_id')

        if not event_id:
            return jsonify({'error': 'event_id es obligatorio'}), 400

        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT 
                u.id,
                u.nombre,
                u.apellidoP,
                u.apellidoM,
                u.boleta
            FROM inscripciones_evento i
            JOIN usuarios u ON i.usuario_id = u.id
            WHERE i.evento_id = %s
        """, (event_id,))

        rows = cursor.fetchall()

        cursor.close()
        conn.close()

        if not rows:
            return jsonify({'assistants': []}), 200

        assistants = []
        for r in rows:
            assistants.append({
                'id': r['id'],
                'nombre': r['nombre'],
                'apellidoP': r['apellidoP'],
                'apellidoM': r['apellidoM'],
                'boleta': r['boleta'],
            })

        return jsonify({'assistants': assistants}), 200

    except Exception as e:
        print(f"Error obteniendo asistentes: {e}")
        return jsonify({'error': 'Error interno del servidor'}), 500

from flask import Response, jsonify

@app.route('/assistantImage/<int:usuario_id>', methods=['GET'])
def get_assistant_image(usuario_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("""
            SELECT imagen, mimetype
            FROM foto_perfil
            WHERE usuario_id = %s
        """, (usuario_id,))

        row = cursor.fetchone()

        cursor.close()
        conn.close()

        if not row:
            return '', 404

        return Response(
            row['imagen'],
            mimetype=row['mimetype']
        )

    except Exception as e:
        print(e)
        return '', 500



from flask import request, jsonify
from datetime import datetime, timedelta
import hmac, hashlib, json, time

QR_SECRET = b"CLAVE_SUPER_SECRETA_DEL_BACKEND"
QR_EXP_SECONDS = 60  # 1 minuto

@app.route('/generateQr', methods=['POST'])
@token_required
def generate_qr(user_id):
    data = request.get_json()
    evento_id = data.get('evento_id')

    if not evento_id:
        return jsonify({'error': 'evento_id requerido'}), 400

    payload = {
        'uid': user_id,
        'eid': evento_id,
        'exp': int(time.time()) + QR_EXP_SECONDS
    }

    payload_str = json.dumps(payload, separators=(',', ':'))

    signature = hmac.new(
        QR_SECRET,
        payload_str.encode(),
        hashlib.sha256
    ).hexdigest()

    payload['sig'] = signature

    return jsonify(payload), 200

@app.route('/validateQr', methods=['POST'])
def validate_qr():
    data = request.get_json()

    sig = data.pop('sig', None)
    if not sig:
        return jsonify({'valid': False, 'error': 'Firma faltante'}), 400

    payload_str = json.dumps(data, separators=(',', ':'))

    expected_sig = hmac.new(
        QR_SECRET,
        payload_str.encode(),
        hashlib.sha256
    ).hexdigest()

    if not hmac.compare_digest(sig, expected_sig):
        return jsonify({'valid': False, 'error': 'Firma inválida'}), 401

    if data['exp'] < int(time.time()):
        return jsonify({'valid': False, 'error': 'QR expirado'}), 401

    return jsonify({
        'valid': True,
        'usuario_id': data['uid'],
        'evento_id': data['eid']
    }), 200

@app.route('/cancelRegistration/<int:evento_id>', methods=['DELETE'])
@token_required
def cancel_registration(user_id, evento_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor()

        cursor.execute("""
            DELETE FROM inscripciones_evento
            WHERE usuario_id = %s AND evento_id = %s
        """, (user_id, evento_id))

        if cursor.rowcount == 0:
            conn.close()
            return jsonify({'message': 'No había registro para eliminar'}), 404

        conn.commit()
        cursor.close()
        conn.close()

        return jsonify({'message': 'Registro cancelado correctamente'}), 200

    except Exception as e:
        print(f"Error cancelando registro: {e}")
        return jsonify({'error': 'Error interno del servidor'}), 500

@app.route('/updateEvent/<int:evento_id>', methods=['PUT'])
@token_required
def edit_event(usuario_id, evento_id):
    try:
        data = request.get_json()
        nombre = data.get('nombre')
        descripcion = data.get('descripcion')
        lugar = data.get('lugar')
        fecha = data.get('fecha')
        hora = data.get('hora')
        categoria = data.get('categoria')

        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        # Verificar que sea el organizador
        cursor.execute("SELECT id_organizador, nombre FROM eventos WHERE id_evento = %s", (evento_id,))
        event = cursor.fetchone()
        if not event:
            return jsonify({'error': 'Evento no encontrado'}), 404
        if event['id_organizador'] != usuario_id:
            return jsonify({'error': 'No autorizado'}), 403

        # Actualizar evento
        cursor.execute(
            """
            UPDATE eventos
            SET nombre=%s, descripcion=%s, lugar=%s, fecha=%s, hora=%s, categoria=%s
            WHERE id_evento=%s
            """,
            (nombre, descripcion, lugar, fecha, hora, categoria, evento_id)
        )

        # Obtener usuarios inscritos
        cursor.execute("SELECT usuario_id FROM inscripciones_evento WHERE evento_id = %s", (evento_id,))
        inscritos = cursor.fetchall()

        # Enviar notificaciones de actualización
        for u in inscritos:
            cursor.execute(
                """
                INSERT INTO notificaciones (usuario_id, titulo, descripcion)
                VALUES (%s, %s, %s)
                """,
                (
                    u['usuario_id'],
                    f'Evento actualizado: {nombre}',
                    'El evento ha sido modificado por el organizador. Revisa los cambios.',
                )
            )

        conn.commit()
        cursor.close()
        conn.close()

        return jsonify({'message': 'Evento actualizado y notificaciones enviadas'}), 200

    except Exception as e:
        print(f"Error editando evento: {e}")
        return jsonify({'error': 'Error interno'}), 500

@app.route('/cancelEvent/<int:evento_id>', methods=['PUT'])
@token_required
def cancel_event(usuario_id, evento_id):
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        # 1️⃣ Obtener el evento para título y verificar propietario
        cursor.execute("SELECT nombre, id_organizador FROM eventos WHERE id_evento = %s", (evento_id,))
        event = cursor.fetchone()
        if not event:
            return jsonify({'error': 'Evento no encontrado'}), 404
        if event['id_organizador'] != usuario_id:
            return jsonify({'error': 'No autorizado'}), 403

        # 2️⃣ Actualizar estado
        cursor.execute("UPDATE eventos SET estado = %s WHERE id_evento = %s", ('cancelado', evento_id))

        # 3️⃣ Obtener usuarios inscritos
        cursor.execute("SELECT usuario_id FROM inscripciones_evento WHERE evento_id = %s", (evento_id,))
        inscritos = cursor.fetchall()

        # 4️⃣ Insertar notificaciones
        for u in inscritos:
            cursor.execute(
                """
                INSERT INTO notificaciones (usuario_id, titulo, descripcion)
                VALUES (%s, %s, %s)
                """,
                (
                    u['usuario_id'],
                    f'Evento cancelado: {event["nombre"]}',
                    'El evento ha sido cancelado por el organizador.',
                )
            )

        conn.commit()
        cursor.close()
        conn.close()

        return jsonify({'message': 'Evento cancelado y notificaciones enviadas'}), 200

    except Exception as e:
        print(f"Error cancelando evento: {e}")
        return jsonify({'error': 'Error interno'}), 500



if __name__ == "__main__":
    app.run(debug=True)


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)

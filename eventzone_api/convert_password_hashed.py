import bcrypt

def main():
    contrasena_plana = input("Ingresa la contraseña a hashear: ")

    # Generar salt y hash
    salt = bcrypt.gensalt()
    hashed = bcrypt.hashpw(contrasena_plana.encode("utf-8"), salt)

    # Convertir bytes → string
    hashed_str = hashed.decode("utf-8")

    print("\nHash generado:")
    print(hashed_str)

if __name__ == "__main__":
    main()

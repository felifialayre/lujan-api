# language: es
Característica: Registro de usuarios
  Como usuario
  Quiero registrarme con mi mail
  Para que el bot me asocie con mi cuenta de Netflix.

  Regla: Registración única
    Escenario: R1 - Usuario no registrado envía un mensaje por primera vez
      Dado que el usuario no está registrado en el sistema
      Cuando el usuario envía un mensaje
      Entonces el bot responde con el mensaje "Veo que aún no te registraste. Por favor antes de seguir, decime tu mail 👋 ✨"

    @wip
    Escenario: R2 - Registro exitoso con un mail válido
      Dado que el usuario no está registrado en el sistema
      Y el bot le pidió que se registre
      Cuando ingreso el mail "juan@gmail.com"
      Entonces el bot responde con el mensaje "¡Registrado exitosamente! ☺️ ¿Qué querés hacer hoy?"
      Y el usuario queda registrado

    @wip
    Escenario: R3 - Intento de registro con un mail de formato inválido
      Dado que el usuario no está registrado en el sistema
      Y el bot le pidió que se registre
      Cuando ingreso el mail "juan@com"
      Entonces el bot responde con el mensaje "El mail debe tener formato 'usuario@...'"
      Y el usuario no queda registrado

  Regla: Si ya está registrado, el bot no vuelve a pedir el mail
    @wip
    Escenario: R4 - Usuario ya registrado envía un mensaje
      Dado que el usuario ya está registrado en el sistema
      Cuando el usuario envía un mensaje
      Entonces el bot responde con el mensaje "¿Qué querés hacer hoy?"

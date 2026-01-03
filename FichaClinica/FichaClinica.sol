// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract FichaClinica {
    
    // 1. Estructura para almacenar los datos de salud 
    struct DatosSalud {
        string descripcion; // Ej: "Diabetes Tipo 2"
        string tratamiento; // Ej: "Metformina 850mg"
        bool existe;        // Para verificar si la ficha ya fue creada
    }

    // 2. Mapping para relacionar la dirección Ethereum con los datos 
    // 'private' asegura que solo se pueda acceder a través de nuestras funciones (Control de Acceso)
    mapping(address => DatosSalud) private fichas;

    // 3. Evento que se emite al actualizar la ficha 
    event FichaActualizada(address indexed paciente, string tipoMovimiento);

    // FUNCION 1: Almacenar (Crear primera vez)
    function almacenarDatos(string memory _descripcion, string memory _tratamiento) public {
        // Verificamos que no exista ya (opcional, pero buena práctica)
        require(!fichas[msg.sender].existe, "La ficha ya existe. Usa modificar.");

        fichas[msg.sender] = DatosSalud(_descripcion, _tratamiento, true);
        
        emit FichaActualizada(msg.sender, "Ficha Creada");
    }

    // FUNCION 2: Modificar (Actualizar datos existentes) 
    // Solo el dueño (msg.sender) puede modificar porque el mapping usa su propia dirección
    function modificarDatos(string memory _descripcion, string memory _tratamiento) public {
        require(fichas[msg.sender].existe, "No tienes una ficha creada para modificar.");

        fichas[msg.sender].descripcion = _descripcion;
        fichas[msg.sender].tratamiento = _tratamiento;

        emit FichaActualizada(msg.sender, "Ficha Modificada");
    }

    // FUNCION 3: Recuperar (Leer datos) 
    // Solo devuelve los datos de quien llama a la función (msg.sender)
    function recuperarDatos() public view returns (string memory, string memory) {
        require(fichas[msg.sender].existe, "No tienes una ficha creada.");
        return (fichas[msg.sender].descripcion, fichas[msg.sender].tratamiento);
    }
}
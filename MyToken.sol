// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

interface MyTokenInterface {
    function totalSupply() external view returns (uint);
    function balanceOf(address _tokenOwner) external view returns (uint);
    function transfer(address _recipient, uint _amount) external returns (bool);
    function approve(address spender, uint _amount) external returns (bool);
    function allowance(address _owner, address spender) external view returns (uint);
    function transferFrom(address _owner, address _buyer, uint _amount) external payable returns (bool);
}

contract MyToken is MyTokenInterface {

    // NUEVA VARIABLE: Almacena la dirección del dueño del contrato.
    address public owner;

    // NUEVO MODIFICADOR: Restringe la ejecución de funciones solo al dueño.
    modifier onlyOwner() {
        require(msg.sender == owner, "Solo el dueno puede ejecutar esta funcion.");
        _;
    }

    // Establece el nombre del token.
    string public constant name = unicode"Introducción a Blockchain";

    // Establece el símbolo que representa el token.
    string public constant symbol = "IBTOK";

    // Establece la cantidad de decimales a considerar en todas las operaciones.
    uint8 public constant decimals = 18;

    // Variable de estado para almacenar el suministro total de tokens
    uint private totalSupply_;
    
    // Mapping para guardar el balance de cada holder del token
    mapping (address => uint) balances;

    // Mapping para implementar la delegación de transferencias
    mapping (address => mapping (address => uint)) allowed;

    // Declara eventos para guardar información de transferencias y autorizaciones de emisión
    // en los "logs" de la blockchain
    event Transfer(address indexed _from, address indexed _to, uint _amount);
    event Approval(address indexed _owner, address indexed _spender, uint _amount);

    // La primera (y única) vez que se despliega el contrato, se establece el sumimistro total del token.
    // Este sumistro queda en posesión de quien ejecuta (sender) el contrato por primera vez,
    // quien se asume, es el dueño del mismo.
    // CONSTRUCTOR MODIFICADO: Se establece el dueño y el suministro inicial.
    constructor (uint _initialSupply) {
        // Se establece el owner del contrato (quien lo despliega)
        owner = msg.sender;
        
        // Se calcula el suministro total
        totalSupply_ = _initialSupply * 10 ** uint(decimals);
        
        // El suministro inicial queda en posesión del dueño
        balances[msg.sender] = totalSupply_;
    }

    // NUEVA FUNCIÓN REQUERIDA: Aumenta el suministro total (Minting).
    // REQUISITOS: Solo el dueño puede ejecutarla (onlyOwner) y emite un evento (Transfer).
    function increaseTotalSupply(uint _newTokensAmount) public onlyOwner returns (bool) {
        // Calcular la cantidad con decimales
        uint amount = _newTokensAmount * 10 ** uint(decimals);
        
        // 1. Aumenta el totalSupply_
        totalSupply_ += amount;
        
        // 2. Aumenta el balance del owner (msg.sender)
        balances[msg.sender] += amount;

        // 3. Emite el evento que registra la wallet (msg.sender) y la cantidad (amount)
        // address(0) representa que los tokens son "creados" o "minteados"
        emit Transfer(address(0), msg.sender, amount);
        
        return true;
    }

    // Devuelve la cantidad total, o suministro total, de tokens.
    function totalSupply() public override view returns (uint) {       
        return totalSupply_; 
    }

    // Devuelve el número de tokens en posesión de una cuenta específica.
    function balanceOf(address _tokenOwner) override public view returns (uint) {
        return balances[_tokenOwner];
    }

    // Permite a una dirección (sender) transferir una cantidad de tokens a otra dirección.
    function transfer(address _recipient, uint _amount) override public returns (bool) {
        require(_amount <= balances[msg.sender]);
        balances[msg.sender] -= _amount;
        balances[_recipient] += _amount;

        // Emite el evento que registra la información de la transferencia en los logs
        // de la blockchain.
        emit Transfer(msg.sender, _recipient, _amount);
        return true;
    }

    // Implementa la delegación de transferencia, al autorizar a un gastador (spender),
    // a retirar tokens en nombre del dueño de la cuenta.
    function approve(address _spender, uint _amount) override public returns (bool) {        
        allowed[msg.sender][_spender] = _amount;
        
        // Emite el evento que registra la autorización de emisión en los logs
        // de la blockchain.
        emit Approval(msg.sender, _spender, _amount);
        return true;
    }

    // Devuelve el monto restante que el gastador (spender) todavía está autorizado a retirar
    // de la cuenta del propietario (owner).
    function allowance(address _owner, address _spender) override public view returns (uint) {
        return allowed[_owner][_spender];
    }

    // Realiza la delegación de transferencia al permitir a un gastador (sender), en nombre
    // del dueño de la cuenta (owner), transferir tokens a otra cuenta (buyer). La cantidad de
    // tokens transferidos no puede ser mayor a la cantidad que el gastador aún está autorizado
    // a retirar (allowed).
    function transferFrom(address _owner, address _buyer, uint _amount) override public payable returns (bool) {
        require(_amount <= balances[_owner]);
        require(_amount <= allowed[_owner][msg.sender]);

        balances[_owner] -= _amount;
        allowed[_owner][msg.sender] -= _amount;
        balances[_buyer] += _amount;

        // Emite el evento que registra la información de la transferencia en los logs
        // de la blockchain.
        emit Transfer(_owner, _buyer, _amount);
        return true;
    }
}


const hre = require("hardhat");

async function main() {
  // 1. Desplegar primero
  const FichaClinica = await hre.ethers.getContractFactory("FichaClinica");
  const ficha = await FichaClinica.deploy();
  await ficha.deployed();
  console.log("--- Inicio de la DEMO ---");
  console.log("Contrato desplegado en:", ficha.address);

  // Obtener dos usuarios simulados (signers)
  const [paciente1, paciente2] = await hre.ethers.getSigners();

  // --- ESCENARIO 1: Paciente 1 guarda sus datos ---
  console.log("\n1. Paciente 1 guardando datos...");
  let tx = await ficha.connect(paciente1).almacenarDatos("Hipertension", "Enalapril");
  await tx.wait(); // Esperar confirmacion
  console.log("Datos guardados.");

  // --- ESCENARIO 2: Paciente 1 lee sus datos ---
  console.log("\n2. Paciente 1 leyendo sus datos...");
  let datos = await ficha.connect(paciente1).recuperarDatos();
  console.log(`Resultado: Condicion: ${datos[0]}, Tratamiento: ${datos[1]}`);

  // --- ESCENARIO 3: Paciente 1 modifica sus datos ---
  console.log("\n3. Paciente 1 actualizando tratamiento...");
  tx = await ficha.connect(paciente1).modificarDatos("Hipertension", "Losartan (Dosis doble)");
  await tx.wait();
  datos = await ficha.connect(paciente1).recuperarDatos();
  console.log(`Nuevos datos: ${datos[0]}, ${datos[1]}`);

  // --- ESCENARIO 4: Paciente 2 intenta leer datos (debe fallar o estar vacío) ---
  console.log("\n4. Paciente 2 intenta leer datos (no tiene ficha)...");
  try {
      await ficha.connect(paciente2).recuperarDatos();
  } catch (error) {
      console.log("Error esperado: Paciente 2 no puede leer porque no ha creado ficha.");
  }
  
  console.log("\n--- Fin de la DEMO ---");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
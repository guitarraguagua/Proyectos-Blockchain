const hre = require("hardhat");

async function main() {
  // Obtenemos la fábrica del contrato
  const FichaClinica = await hre.ethers.getContractFactory("FichaClinica");
  
  // Desplegamos
  const ficha = await FichaClinica.deploy();

  await ficha.deployed();

  console.log("FichaClinica desplegada en la direccion:", ficha.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
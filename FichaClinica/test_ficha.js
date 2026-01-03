const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("FichaClinica", function () {
  it("Debe permitir a un usuario crear y recuperar su ficha", async function () {
    // Desplegar contrato
    const FichaClinica = await ethers.getContractFactory("FichaClinica");
    const fichaClinica = await FichaClinica.deploy();
    await fichaClinica.deployed();

    const [paciente] = await ethers.getSigners();

    // 1. Almacenar datos
    await fichaClinica.connect(paciente).almacenarDatos("Gripe", "Paracetamol");

    // 2. Recuperar datos
    const datos = await fichaClinica.connect(paciente).recuperarDatos();
    
    // Verificar que coinciden
    expect(datos[0]).to.equal("Gripe");
    expect(datos[1]).to.equal("Paracetamol");
  });

  it("Debe permitir modificar la ficha", async function () {
    const FichaClinica = await ethers.getContractFactory("FichaClinica");
    const fichaClinica = await FichaClinica.deploy();
    await fichaClinica.deployed();
    const [paciente] = await ethers.getSigners();

    // Crear y luego modificar
    await fichaClinica.connect(paciente).almacenarDatos("Alergia", "Loratadina");
    await fichaClinica.connect(paciente).modificarDatos("Alergia Severa", "Corticoides");

    const datos = await fichaClinica.connect(paciente).recuperarDatos();
    expect(datos[1]).to.equal("Corticoides");
  });
});
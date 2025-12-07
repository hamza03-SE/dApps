module.exports = {
  networks: {
    // Configuration pour Ganache
    development: {
      host: "127.0.0.1",   // Adresse locale de Ganache
      port: 7545,          // Port par défaut de Ganache GUI (si tu utilises npx ganache → remplacer par 8545)
      network_id: "*",     // Permet d'accepter n'importe quel network id
    },
  },

  mocha: {
    // timeout: 100000
  },

  compilers: {
    solc: {
      version: "0.8.21", // Correspond à la version du TP et de ton contrat
    },
  },

  // Emplacement où Truffle va mettre les fichiers JSON (ABI + adresse)
  contracts_build_directory: "./src/artifacts/",
};

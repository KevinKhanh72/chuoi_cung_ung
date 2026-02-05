import hardhatToolboxMochaEthersPlugin from "@nomicfoundation/hardhat-toolbox-mocha-ethers";
import { defineConfig } from "hardhat/config";

export default defineConfig({
  plugins: [hardhatToolboxMochaEthersPlugin],

  solidity: {
    profiles: {
      default: {
        version: "0.8.28",
      },
      production: {
        version: "0.8.28",
        settings: {
          optimizer: {
            enabled: true,
            runs: 200,
          },
        },
      },
    },
  },

  networks: {
    // ===== LOCAL SIMULATED =====
    hardhatMainnet: {
      type: "edr-simulated",
      chainType: "l1",
    },
    hardhatOp: {
      type: "edr-simulated",
      chainType: "op",
    },

    // ===== HOODI (KHÔNG DÙNG CHO ĐỒ ÁN) =====
    hoodi: {
      type: "http",
      chainType: "l1",
      url: "https://0xrpc.io/hoodi",
      accounts: [
        "3e3d0b6d50e31136c4565e943776fed2ec494dbbe5413c25f0f8be3626c047ed",
      ],
    },

    // ===== SEPOLIA (CÁI CHÚNG TA CẦN) =====
    sepolia: {
      type: "http",
      chainType: "l1",
      url: "https://ethereum-sepolia-rpc.publicnode.com", // 🔴 THAY BẰNG RPC CỦA BẠN
      accounts: [
        "3e3d0b6d50e31136c4565e943776fed2ec494dbbe5413c25f0f8be3626c047ed", // 🔴 DÁN PRIVATE KEY ACCOUNT 1
      ],
    },
  },
});

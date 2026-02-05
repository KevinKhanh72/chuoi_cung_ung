import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

const GroupModule = buildModule("GroupModule", (m) => {
  const GroupKTK = m.contract("GroupKTK");

  return { GroupKTK };
});

export default GroupModule;

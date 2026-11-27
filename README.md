<div align="center">

# 💊 Blockchain Drug Supply Chain

### Trace every medicine from factory to patient.

An Ethereum **supply-chain DApp** that tracks medicine batches through **Manufacturer → Distributor → Retailer → Pharmacy → Patient**. Each batch has a unique ID, every hand-off is recorded on-chain, and a doctor can look up a patient's medicines by their ID.

![Solidity](https://img.shields.io/badge/Solidity-smart%20contract-363636?logo=solidity&logoColor=white)
![React](https://img.shields.io/badge/React-17-61DAFB?logo=react&logoColor=black)
![Web3](https://img.shields.io/badge/web3.js-1.x-F16822)
![Truffle](https://img.shields.io/badge/Truffle-framework-5E464D)

</div>

---

## 🔗 Lifecycle

```
Owner registers roles
   │
Manufacturer ─► Distributor ─► Retailer ─► Pharmacy ─► Sold to patient (ID)
   addMedicine   distribute      retail       sell          │
                                                     Doctor: getDrugsByAadhar
```

## ✨ Smart contract (`SupplyChain.sol`)

- **Roles:** `addManufacturer` (owner only), `addDistributor`, `addRetailer`, `addPharmacy`
- **Batches:** `addMedicine`, `manufactureMedicine`, `distributeMedicine`, `retailMedicine`, `sellMedicine`
- **Queries:** `getMedicineStage`, `getRoleIDs` (who handled a batch) and `getDrugsByAadhar`
- **Events** for every role added, stage change, sale and doctor access, giving a complete audit trail

## 🖥️ React frontend (`client/`)

Separate menus for each actor: **Owner**, **Manufacturer**, **Supply chain**, **Customer** and **Doctor**, connected through web3.js and MetaMask.

## 🚀 Run it

```bash
truffle migrate --reset          # deploy contracts (e.g. to Ganache)
cd client && npm install && npm start
```

Connect MetaMask to the same network and import the deployer account to act as owner.
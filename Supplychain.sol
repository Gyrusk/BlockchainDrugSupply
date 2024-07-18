// SPDX-License-Identifier: MIT
pragma solidity >=0.4.22 <0.9.0;

contract SupplyChain {
    address public owner;

    event LogManufacturerAdded(address indexed addr, string name, string place);
    event LogDistributorAdded(address indexed addr, string name, string place);
    event LogRetailerAdded(address indexed addr, string name, string place);
    event LogPharmacyAdded(address indexed addr, string name, string place);
    event LogMedicineAdded(uint256 indexed id, string name, string description);
    event LogMedicineStageUpdated(uint256 indexed id, string stage);
    event LogMedicineSold(uint256 indexed batchID, uint256 aadharID);
    event LogDoctorAccess(address indexed doctor, uint256 aadharID, uint256[] batchIDs);

    constructor() {
        owner = msg.sender;
    }

    modifier onlyByOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    enum STAGE {
        Manufacture,
        Distribution,
        Retail,
        Pharmacy,
        Patient
    }

    struct Role {
        address addr;
        string name;
        string place;
    }

    struct Medicine {
        uint256 id;
        string name;
        string description;
        STAGE stage;
        address manufacturer;
        address distributor;
        address retailer;
        address pharmacy;
    }

    struct MedicineBatch {
        uint256 batchID;
        uint256 medicineID;
        bool sold;
        mapping(uint256 => bool) aadharToSold; // Maps Aadhar IDs to whether the batch was sold to them
        STAGE[] stages;
    }

    mapping(address => Role) public manufacturers;
    mapping(address => Role) public distributors;
    mapping(address => Role) public retailers;
    mapping(address => Role) public pharmacies;

    mapping(uint256 => Medicine) public medicines;
    mapping(uint256 => MedicineBatch) public medicineBatches;
    uint256 public medicineCounter;

    // Role management functions

    function addManufacturer(address _address, string memory _name, string memory _place) public onlyByOwner {
        manufacturers[_address] = Role(_address, _name, _place);
        emit LogManufacturerAdded(_address, _name, _place);
    }

    function addDistributor(address _address, string memory _name, string memory _place) public {
        require(manufacturers[msg.sender].addr == msg.sender, "Only manufacturers can add distributors");
        distributors[_address] = Role(_address, _name, _place);
        emit LogDistributorAdded(_address, _name, _place);
    }

    function addRetailer(address _address, string memory _name, string memory _place) public {
        require(distributors[msg.sender].addr == msg.sender, "Only distributors can add retailers");
        retailers[_address] = Role(_address, _name, _place);
        emit LogRetailerAdded(_address, _name, _place);
    }

    function addPharmacy(address _address, string memory _name, string memory _place) public {
        require(retailers[msg.sender].addr == msg.sender, "Only retailers can add pharmacies");
        pharmacies[_address] = Role(_address, _name, _place);
        emit LogPharmacyAdded(_address, _name, _place);
    }

    // Medicine management functions

    function addMedicine(uint256 _batchID, string memory _name, string memory _description) public {
        require(manufacturers[msg.sender].addr == msg.sender, "Only manufacturers can add medicines");

        medicines[_batchID] = Medicine(_batchID, _name, _description, STAGE.Manufacture, msg.sender, address(0), address(0), address(0));
        medicineBatches[_batchID].batchID = _batchID;
        medicineBatches[_batchID].medicineID = _batchID;
        medicineBatches[_batchID].sold = false;
        medicineBatches[_batchID].stages.push(STAGE.Manufacture);
        medicineCounter++;

        emit LogMedicineAdded(_batchID, _name, _description);
        emit LogMedicineStageUpdated(_batchID, "Manufacture Stage");
    }

    function manufactureMedicine(uint256 _batchID) public {
        require(medicines[_batchID].id == _batchID, "Invalid batch ID");
        require(manufacturers[msg.sender].addr == msg.sender, "Only manufacturers can manufacture");

        medicines[_batchID].stage = STAGE.Distribution;
        medicines[_batchID].distributor = msg.sender;
        medicineBatches[_batchID].stages.push(STAGE.Distribution);

        emit LogMedicineStageUpdated(_batchID, "Distribution Stage");
    }

    function distributeMedicine(uint256 _batchID) public {
        require(medicines[_batchID].id == _batchID, "Invalid batch ID");
        require(distributors[msg.sender].addr == msg.sender, "Only distributors can distribute");

        medicines[_batchID].stage = STAGE.Retail;
        medicines[_batchID].retailer = msg.sender;
        medicineBatches[_batchID].stages.push(STAGE.Retail);

        emit LogMedicineStageUpdated(_batchID, "Retail Stage");
    }

    function retailMedicine(uint256 _batchID) public {
        require(medicines[_batchID].id == _batchID, "Invalid batch ID");
        require(retailers[msg.sender].addr == msg.sender, "Only retailers can retail");

        medicines[_batchID].stage = STAGE.Pharmacy;
        medicines[_batchID].pharmacy = msg.sender;
        medicineBatches[_batchID].stages.push(STAGE.Pharmacy);

        emit LogMedicineStageUpdated(_batchID, "Pharmacy Stage");
    }

    function sellMedicine(uint256 _batchID, uint256 _aadharID) public {
        require(medicines[_batchID].id == _batchID, "Invalid batch ID");
        require(pharmacies[msg.sender].addr == msg.sender, "Only pharmacies can sell");

        medicineBatches[_batchID].aadharToSold[_aadharID] = true;
        medicineBatches[_batchID].stages.push(STAGE.Patient);

        emit LogMedicineSold(_batchID, _aadharID);
    }

    // Query functions

    function getMedicineStage(uint256 _batchID) public view returns (STAGE) {
        require(medicines[_batchID].id == _batchID, "Invalid batch ID");
        return medicines[_batchID].stage;
    }

    function getRoleIDs(uint256 _batchID) public view returns (address, address, address, address) {
        return (
            medicines[_batchID].manufacturer,
            medicines[_batchID].distributor,
            medicines[_batchID].retailer,
            medicines[_batchID].pharmacy
        );
    }

    function getDrugsByAadhar(uint256 _aadharID) public view returns (uint256[] memory) {
        uint256[] memory batchIDs = new uint256[](medicineCounter);
        uint256 count = 0;

        for (uint256 j = 1; j <= medicineCounter; j++) {
            if (medicineBatches[j].aadharToSold[_aadharID]) {
                batchIDs[count] = medicineBatches[j].batchID;
                count++;
            }
        }

        uint256[] memory result = new uint256[](count);
        for (uint256 i = 0; i < count; i++) {
            result[i] = batchIDs[i];
        }

        return result;
    }
}

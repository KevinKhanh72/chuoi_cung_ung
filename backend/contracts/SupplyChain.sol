// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SupplyChainV3 {

    // ===== ENUM TRẠNG THÁI =====
    enum Status {
        CREATED,
        SHIPPED,
        RECEIVED
    }

    // ===== STRUCT LỊCH SỬ =====
    struct History {
        Status status;
        address updatedBy;
        uint256 timestamp;
    }

    // ===== STRUCT SẢN PHẨM =====
    struct Product {
        uint256 id;
        string name;
        Status currentStatus;

        address manufacturer;
        address[] deliveries;   // 👈 Delivery (thay cho Shipper)
        address retailer;

        History[] history;
    }

    // ===== STORAGE =====
    uint256 public productCount;
    mapping(uint256 => Product) private products;

    // ===== EVENTS =====
    event ProductCreated(uint256 productId, string name);
    event DeliveriesUpdated(uint256 productId);
    event ProductShipped(uint256 productId, address delivery);
    event ProductReceived(uint256 productId, address retailer);

    // =====================================================
    // 1️⃣ TẠO SẢN PHẨM (MANUFACTURER)
    // =====================================================
    function createProduct(
        string memory _name,
        address[] memory _deliveries,
        address _retailer
    ) public {
        require(_deliveries.length > 0, "Deliveries required");
        require(_retailer != address(0), "Invalid retailer");

        productCount++;

        Product storage p = products[productCount];
        p.id = productCount;
        p.name = _name;
        p.currentStatus = Status.CREATED;

        p.manufacturer = msg.sender;
        p.deliveries = _deliveries;
        p.retailer = _retailer;

        p.history.push(
            History(Status.CREATED, msg.sender, block.timestamp)
        );

        emit ProductCreated(productCount, _name);
    }

    // =====================================================
    // 2️⃣ ĐỔI DELIVERY (CHỈ MANUFACTURER, KHI CHƯA SHIP)
    // =====================================================
    function updateDeliveries(
        uint256 _productId,
        address[] memory _newDeliveries
    ) public {
        Product storage p = products[_productId];

        require(p.id != 0, "Product not exist");
        require(msg.sender == p.manufacturer, "Only manufacturer");
        require(p.currentStatus == Status.CREATED, "Already shipped");
        require(_newDeliveries.length > 0, "Deliveries required");

        p.deliveries = _newDeliveries;

        emit DeliveriesUpdated(_productId);
    }

// =====================================================
// 3️⃣ DELIVERY SHIP HÀNG (KHÔNG CẦN CHỮ KÝ)
// =====================================================
function shipProduct(uint256 _productId) public {
    Product storage p = products[_productId];

    require(p.id != 0, "Product not exist");
    require(p.currentStatus == Status.CREATED, "Invalid status");
    require(isValidDelivery(p, msg.sender), "Not authorized delivery");

    p.currentStatus = Status.SHIPPED;
    p.history.push(
        History(Status.SHIPPED, msg.sender, block.timestamp)
    );

    emit ProductShipped(_productId, msg.sender);
}

    // =====================================================
    // 4️⃣ RETAILER NHẬN HÀNG
    // =====================================================
    function receiveProduct(uint256 _productId) public {
        Product storage p = products[_productId];

        require(p.id != 0, "Product not exist");
        require(p.currentStatus == Status.SHIPPED, "Invalid status");
        require(msg.sender == p.retailer, "Only retailer");

        p.currentStatus = Status.RECEIVED;
        p.history.push(
            History(Status.RECEIVED, msg.sender, block.timestamp)
        );

        emit ProductReceived(_productId, msg.sender);
    }

    // =====================================================
    // INTERNAL: KIỂM TRA DELIVERY
    // =====================================================
    function isValidDelivery(Product storage p, address _addr)
        internal
        view
        returns (bool)
    {
        for (uint256 i = 0; i < p.deliveries.length; i++) {
            if (p.deliveries[i] == _addr) {
                return true;
            }
        }
        return false;
    }

    // =====================================================
    // VERIFY CHỮ KÝ
    // =====================================================
    function recoverSigner(bytes32 _hash, bytes memory _signature)
        internal
        pure
        returns (address)
    {
        bytes32 ethHash = keccak256(
            abi.encodePacked("\x19Ethereum Signed Message:\n32", _hash)
        );

        (bytes32 r, bytes32 s, uint8 v) = splitSignature(_signature);
        return ecrecover(ethHash, v, r, s);
    }

    function splitSignature(bytes memory sig)
        internal
        pure
        returns (bytes32 r, bytes32 s, uint8 v)
    {
        require(sig.length == 65, "Invalid signature length");

        assembly {
            r := mload(add(sig, 32))
            s := mload(add(sig, 64))
            v := byte(0, mload(add(sig, 96)))
        }
    }

    // =====================================================
    // VIEW FUNCTIONS
    // =====================================================
    function getProduct(uint256 _productId)
        public
        view
        returns (
            uint256,
            string memory,
            Status,
            address,
            address[] memory,
            address
        )
    {
        Product storage p = products[_productId];
        require(p.id != 0, "Product not exist");

        return (
            p.id,
            p.name,
            p.currentStatus,
            p.manufacturer,
            p.deliveries,
            p.retailer
        );
    }

    function getHistoryCount(uint256 _productId)
        public
        view
        returns (uint256)
    {
        return products[_productId].history.length;
    }

    function getHistoryByIndex(uint256 _productId, uint256 _index)
        public
        view
        returns (Status, address, uint256)
    {
        History storage h = products[_productId].history[_index];
        return (h.status, h.updatedBy, h.timestamp);
    }
}

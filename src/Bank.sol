// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Bank {
    address public admin;
    mapping(address => uint256) public deposits;
    address[3] public topDepositors;
    uint256[3] public topAmounts;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(uint256 amount);
    event AdminTransferred(address indexed oldAdmin, address indexed newAdmin);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Not admin");
        _;
    }

    constructor() {
        admin = msg.sender;
    }

    // 转移管理员权限
    function transferAdmin(address newAdmin) public onlyAdmin {
        require(newAdmin != address(0), "New admin cannot be zero address");
        address oldAdmin = admin;
        admin = newAdmin;
        emit AdminTransferred(oldAdmin, newAdmin);
    }

    // 内部函数：处理存款逻辑
    function _deposit() internal {
        deposits[msg.sender] += msg.value;
        
        updateTopDepositors(msg.sender, deposits[msg.sender]);
        
        emit Deposit(msg.sender, msg.value);
    }

    receive() external payable virtual {
        _deposit();
    }

    function updateTopDepositors(address user, uint256 amount) internal {
        // 检查是否能进入前3
        if (amount > topAmounts[2]) {
            // 找到插入位置
            if (amount > topAmounts[0]) {
                // 第一名
                topAmounts[2] = topAmounts[1];
                topDepositors[2] = topDepositors[1];
                topAmounts[1] = topAmounts[0];
                topDepositors[1] = topDepositors[0];
                topAmounts[0] = amount;
                topDepositors[0] = user;
            } else if (amount > topAmounts[1]) {
                // 第二名
                topAmounts[2] = topAmounts[1];
                topDepositors[2] = topDepositors[1];
                topAmounts[1] = amount;
                topDepositors[1] = user;
            } else {
                // 第三名
                topAmounts[2] = amount;
                topDepositors[2] = user;
            }
        }
    }

    function withdraw() public onlyAdmin {
        uint256 balance = address(this).balance;
        require(balance > 0, "No ETH to withdraw");
        
        (bool success, ) = admin.call{value: balance}("");
        require(success, "Transfer failed");
        
        emit Withdraw(balance);
    }

    function getDeposit(address user) public view returns (uint256) {
        return deposits[user];
    }

    function getTotalDeposit() public view returns (uint256) {
        return address(this).balance;
    }

    function getTopDepositors() public view returns (address[3] memory, uint256[3] memory) {
        return (topDepositors, topAmounts);
    }
}
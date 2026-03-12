// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function transferFrom(address from, address to, uint256 value) external returns (bool);
    function transfer(address to, uint256 value) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface ITokenRecipient {
    function tokensReceived(address from, uint256 amount, bytes calldata data) external;
}

contract TokenBank is ITokenRecipient {
    address public admin;
    IERC20 public token;
    mapping(address => uint256) public deposits;

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(uint256 amount);

    modifier onlyAdmin() {
        require(msg.sender == admin, "Not admin");
        _;
    }

    constructor(address tokenAddress) {
        admin = msg.sender;
        token = IERC20(tokenAddress);
    }

    function deposit(uint256 amount) public {
        require(amount > 0, "Amount must be greater than 0");
        
        // 从用户账户转移token到合约
        require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");
        
        // 更新用户存款记录
        deposits[msg.sender] += amount;
        
        emit Deposit(msg.sender, amount);
    }

    // 实现 ITokenRecipient 接口，处理代币转账回调
    function tokensReceived(address from, uint256 amount, bytes calldata data) external override {
        // 确保只有我们设置的token合约可以调用此函数
        require(msg.sender == address(token), "Only token contract can call this function");
        
        // 更新用户存款记录
        deposits[from] += amount;
        
        emit Deposit(from, amount);
    }

    function withdraw(uint256 amount) public onlyAdmin {
        require(amount > 0, "Amount must be greater than 0");
        require(token.balanceOf(address(this)) >= amount, "Insufficient balance");
        
        // 从合约转移token到管理员账户
        require(token.transfer(admin, amount), "Transfer failed");
        
        emit Withdraw(amount);
    }

    function withdrawAll() public onlyAdmin {
        uint256 balance = token.balanceOf(address(this));
        require(balance > 0, "No tokens to withdraw");
        
        require(token.transfer(admin, balance), "Transfer failed");
        
        emit Withdraw(balance);
    }

    function getUserDeposit(address user) public view returns (uint256) {
        return deposits[user];
    }

    function getTotalDeposit() public view returns (uint256) {
        return token.balanceOf(address(this));
    }
}
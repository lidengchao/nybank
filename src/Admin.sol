// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./Bank.sol";

interface IBigBank {
    function withdraw() external;
}

contract Admin {
    address public owner;
    IBigBank public bigBank;

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    // 设置 BigBank 合约地址
    function setBigBank(address _bigBank) public onlyOwner {
        bigBank = IBigBank(_bigBank);
    }

    // 调用 BigBank 的 withdraw 方法
    function withdrawFromBigBank() public onlyOwner {
        require(address(bigBank) != address(0), "BigBank not set");
        bigBank.withdraw();
    }

    // 接收 ETH
    receive() external payable {}
}
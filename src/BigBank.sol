// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./Bank.sol";

contract BigBank is Bank {
    // 最小存款金额：0.001 ETHnn
    uint256 public constant MIN_DEPOSIT = 0.001 ether;

    // 存款金额限制 modifier
    modifier minimumDeposit() {
        require(msg.value > MIN_DEPOSIT, "Deposit amount must be greater than 0.001 ether");
        _;
    }

    // 重写 receive 函数，添加存款金额限制
    receive() external payable override minimumDeposit {
        _deposit();
    }

    // 添加显式存款函数，也添加存款金额限制
    function deposit() external payable minimumDeposit {
        _deposit();
    }
}
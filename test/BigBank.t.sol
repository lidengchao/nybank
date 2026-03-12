// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import {BigBank} from "../src/BigBank.sol";

contract BigBankTest is Test {
    BigBank public bigBank;
    address public admin;
    address public user1;
    address public user2;
    address public user3;
    address public user4;

    uint256 public constant MIN_DEPOSIT = 0.001 ether;

    function setUp() public {
        admin = address(this);
        user1 = address(1);
        user2 = address(2);
        user3 = address(3);
        user4 = address(4);

        // 部署 BigBank 合约
        bigBank = new BigBank();
    }

    // 测试构造函数是否正确设置管理员
    function test_Constructor() public {
        assertEq(bigBank.admin(), admin);
    }

    // 测试最小存款限制 - 存款金额小于等于最小限制应该失败
    function test_Revert_InsufficientDeposit() public {
        // 尝试存入正好 0.001 ether（应该失败，因为要求大于 0.001）
        vm.deal(user1, MIN_DEPOSIT);
        vm.prank(user1);
        (bool success, ) = address(bigBank).call{value: MIN_DEPOSIT}("");
        assertFalse(success);

        // 尝试存入小于 0.001 ether（应该失败）
        vm.deal(user1, MIN_DEPOSIT - 1 wei);
        vm.prank(user1);
        (success, ) = address(bigBank).call{value: MIN_DEPOSIT - 1 wei}("");
        assertFalse(success);
    }

    // 测试成功存款 - 大于最小限制
    function test_Deposit_Success() public {
        uint256 depositAmount = MIN_DEPOSIT + 1 wei;
        vm.deal(user1, depositAmount);

        // 记录初始余额
        uint256 initialBalance = address(bigBank).balance;

        // 通过 receive 函数存款
        vm.prank(user1);
        (bool success, ) = address(bigBank).call{value: depositAmount}("");
        assertTrue(success);

        // 验证余额增加
        assertEq(address(bigBank).balance, initialBalance + depositAmount);

        // 验证用户存款记录
        assertEq(bigBank.getDeposit(user1), depositAmount);
    }

    // 测试通过 deposit 函数存款
    function test_DepositFunction_Success() public {
        uint256 depositAmount = MIN_DEPOSIT + 1 wei;
        vm.deal(user1, depositAmount);

        // 记录初始余额
        uint256 initialBalance = address(bigBank).balance;

        // 通过 deposit 函数存款
        vm.prank(user1);
        bigBank.deposit{value: depositAmount}();

        // 验证余额增加
        assertEq(address(bigBank).balance, initialBalance + depositAmount);

        // 验证用户存款记录
        assertEq(bigBank.getDeposit(user1), depositAmount);
    }

    // 测试前3名存款者更新
    function test_TopDepositors_Update() public {
        // 存入不同金额
        uint256 amount1 = MIN_DEPOSIT + 100 wei; // 最小
        uint256 amount2 = MIN_DEPOSIT + 200 wei; // 中等
        uint256 amount3 = MIN_DEPOSIT + 300 wei; // 最大
        uint256 amount4 = MIN_DEPOSIT + 50 wei;  // 更小

        vm.deal(user1, amount1);
        vm.deal(user2, amount2);
        vm.deal(user3, amount3);
        vm.deal(user4, amount4);

        // 用户1存款
        vm.prank(user1);
        bigBank.deposit{value: amount1}();

        // 用户2存款
        vm.prank(user2);
        bigBank.deposit{value: amount2}();

        // 用户3存款
        vm.prank(user3);
        bigBank.deposit{value: amount3}();

        // 用户4存款（应该不进入前3）
        vm.prank(user4);
        bigBank.deposit{value: amount4}();

        // 获取前3名存款者
        (address[3] memory topUsers, uint256[3] memory topAmounts) = bigBank.getTopDepositors();

        // 验证前3名排序
        assertEq(topUsers[0], user3); // 最大存款
        assertEq(topAmounts[0], amount3);
        assertEq(topUsers[1], user2); // 中等存款
        assertEq(topAmounts[1], amount2);
        assertEq(topUsers[2], user1); // 最小存款
        assertEq(topAmounts[2], amount1);
    }

    // 测试管理员提取功能
    function test_Withdraw_OnlyAdmin() public {
        // 存入资金
        uint256 depositAmount = MIN_DEPOSIT + 1 wei;
        vm.deal(user1, depositAmount);
        vm.prank(user1);
        bigBank.deposit{value: depositAmount}();

        // 记录初始管理员余额
        uint256 initialAdminBalance = address(admin).balance;

        // 管理员提取
        bigBank.withdraw();

        // 验证合约余额为0
        assertEq(address(bigBank).balance, 0);

        // 验证管理员余额增加
        assertEq(address(admin).balance, initialAdminBalance + depositAmount);
    }

    // 测试非管理员提取应该失败
    function test_Revert_Withdraw_NonAdmin() public {
        // 存入资金
        uint256 depositAmount = MIN_DEPOSIT + 1 wei;
        vm.deal(user1, depositAmount);
        vm.prank(user1);
        bigBank.deposit{value: depositAmount}();

        // 非管理员尝试提取
        vm.prank(user1);
        vm.expectRevert("Not admin");
        bigBank.withdraw();
    }

    // 测试转移管理员权限
    function test_TransferAdmin() public {
        address newAdmin = address(5);

        // 转移管理员权限
        bigBank.transferAdmin(newAdmin);

        // 验证新管理员
        assertEq(bigBank.admin(), newAdmin);

        // 原管理员尝试提取应该失败
        vm.expectRevert("Not admin");
        bigBank.withdraw();

        // 新管理员尝试提取（需要先存入资金）
        uint256 depositAmount = MIN_DEPOSIT + 1 wei;
        vm.deal(user1, depositAmount);
        vm.prank(user1);
        bigBank.deposit{value: depositAmount}();

        // 新管理员提取
        vm.prank(newAdmin);
        bigBank.withdraw();
        assertEq(address(bigBank).balance, 0);
    }

    // 测试获取总存款
    function test_GetTotalDeposit() public {
        uint256 amount1 = MIN_DEPOSIT + 1 wei;
        uint256 amount2 = MIN_DEPOSIT + 2 wei;

        vm.deal(user1, amount1);
        vm.deal(user2, amount2);

        // 存款
        vm.prank(user1);
        bigBank.deposit{value: amount1}();
        vm.prank(user2);
        bigBank.deposit{value: amount2}();

        // 验证总存款
        assertEq(bigBank.getTotalDeposit(), amount1 + amount2);
    }
}

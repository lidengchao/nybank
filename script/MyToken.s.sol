// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import "forge-std/console.sol";
import {MyToken} from "../src/MyToken.sol";

/**
 * @title MyTokenScript
 * @dev 部署 ERC20 token 合约的脚本
 */
contract MyTokenScript is Script {
    function run() external {
        // 开始广播交易
        vm.startBroadcast();

        // 部署 MyToken 合约
        // 参数：
        // 1. 代币名称
        // 2. 代币符号
        // 3. 初始供应量（1000000 * 10^18）
        MyToken myToken = new MyToken(
            "MyToken",  // 代币名称
            "MTK",      // 代币符号
            1000000 ether // 初始供应量
        );

        // 输出合约地址
        console.log("MyToken deployed at:", address(myToken));

        // 结束广播
        vm.stopBroadcast();
    }
}

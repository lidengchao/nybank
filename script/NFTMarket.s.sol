// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import "forge-std/console.sol";
import {NFTMarket} from "../src/NFTMarket.sol";

/**
 * @title NFTMarketScript
 * @dev 部署 NFTMarket 合约的脚本
 */
contract NFTMarketScript is Script {
    function run() external {
        // 开始广播交易
        vm.startBroadcast();

        // 部署 NFTMarket 合约
        // 参数：
        // 1. NFT 合约地址
        // 2. ERC20 代币合约地址
        // 注意：实际部署时需要替换为真实的合约地址
        NFTMarket nftMarket = new NFTMarket(
            0x5FbDB2315678afecb367f032d93F642f64180aa3, // NFT 合约地址（示例）
            0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0  // ERC20 代币合约地址（示例）
        );

        // 输出合约地址
        console.log("NFTMarket deployed at:", address(nftMarket));

        // 结束广播
        vm.stopBroadcast();
    }
}

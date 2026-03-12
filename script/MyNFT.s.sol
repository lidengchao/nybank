// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MyNFT} from "../src/MyNFT.sol";
import "forge-std/console.sol";

contract MyNFTScript is Script {
    function run() public {
        // 如果在命令没有指定账户，从环境变量读取私钥
        // uint256 privateKey = vm.envUint("PRIVATE_KEY");
        
        // 开始广播交易  指定账户了 传无参
        vm.startBroadcast();  

        // 部署 MyNFT 合约
        // 参数：名称、符号、最大供应量、基础 URI
        MyNFT myNFT = new MyNFT(
            "My NFT Collection",
            "MNFT",
            100, // 最大供应量
            "ipfs://bafkreih2t2zdnqm2xty42iwoogmy7ngpigz6peozkkxbaqit6wgf3krkle/" // 基础 URI，实际部署时需要替换为真实的 IPFS 哈希
        );

        // 结束广播
        vm.stopBroadcast();

        // 输出合约地址
        console.log("MyNFT deployed at:", address(myNFT));
    }
}

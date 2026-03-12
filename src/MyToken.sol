// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/token/ERC1363/ERC1363.sol";

/**
 * @title MyToken
 * @dev 基于 OpenZeppelin 的 ERC20 实现，添加了 ERC1363 扩展
 * ERC1363 允许代币接收者在接收代币时执行回调函数
 */
contract MyToken is ERC20, ERC20Burnable, Ownable, ERC20Permit, ERC1363 {
    /**
     * @dev 构造函数
     * @param name 代币名称
     * @param symbol 代币符号
     * @param initialSupply 初始供应量（单位：wei）
     */
    constructor(
        string memory name,
        string memory symbol,
        uint256 initialSupply
    ) ERC20(name, symbol) ERC20Permit(name) Ownable(msg.sender) {
        // 铸造初始供应量给部署者
        _mint(msg.sender, initialSupply);
    }

    /**
     * @dev 铸造新代币（仅所有者）
     * @param to 接收地址
     * @param amount 铸造数量
     */
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
}

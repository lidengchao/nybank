// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC1363/IERC1363Receiver.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title NFTMarket
 * @dev NFT 市场合约，允许使用 ERC20 代币购买 NFT
 */
contract NFTMarket is Ownable, ReentrancyGuard, IERC1363Receiver {
    // NFT 合约地址
    IERC721 public nftContract;
    // ERC20 代币合约地址
    IERC20 public tokenContract;

    // 上架的 NFT 信息
    struct ListedNFT {
        address seller;      // 卖家地址
        uint256 price;       // 价格（单位：ERC20 代币）
        bool isListed;       // 是否上架
    }

    // tokenId => 上架信息
    mapping(uint256 => ListedNFT) public listedNFTs;

    // 事件
    event NFTListed(uint256 indexed tokenId, address indexed seller, uint256 price);
    event NFTUnlisted(uint256 indexed tokenId, address indexed seller);
    event NFTBought(uint256 indexed tokenId, address indexed buyer, address indexed seller, uint256 price);

    /**
     * @dev 构造函数
     * @param _nftContract NFT 合约地址
     * @param _tokenContract ERC20 代币合约地址
     */
    constructor(address _nftContract, address _tokenContract) Ownable(msg.sender) {
        nftContract = IERC721(_nftContract);
        tokenContract = IERC20(_tokenContract);
    }

    /**
     * @dev 上架 NFT
     * @param tokenId NFT 的 tokenId
     * @param price 价格（单位：ERC20 代币）
     */
    function listNFT(uint256 tokenId, uint256 price) external nonReentrant {
        // 检查 NFT 是否属于调用者
        require(nftContract.ownerOf(tokenId) == msg.sender, "Not the owner of NFT");
        // 检查价格是否大于 0
        require(price > 0, "Price must be greater than 0");
        // 检查 NFT 是否已经上架
        require(!listedNFTs[tokenId].isListed, "NFT is already listed");

        // 检查 NFT 是否已批准给市场合约
        require(nftContract.getApproved(tokenId) == address(this) || 
                nftContract.isApprovedForAll(msg.sender, address(this)), 
                "NFT not approved for market");

        // 上架 NFT
        listedNFTs[tokenId] = ListedNFT({
            seller: msg.sender,
            price: price,
            isListed: true
        });

        emit NFTListed(tokenId, msg.sender, price);
    }

    /**
     * @dev 取消上架 NFT
     * @param tokenId NFT 的 tokenId
     */
    function unlistNFT(uint256 tokenId) external nonReentrant {
        // 检查 NFT 是否上架
        require(listedNFTs[tokenId].isListed, "NFT is not listed");
        // 检查调用者是否是卖家
        require(listedNFTs[tokenId].seller == msg.sender, "Not the seller");

        // 取消上架
        listedNFTs[tokenId].isListed = false;

        emit NFTUnlisted(tokenId, msg.sender);
    }

    /**
     * @dev 购买 NFT
     * @param tokenId NFT 的 tokenId
     * @param amount 支付的代币数量
     */
    function buyNFT(uint256 tokenId, uint256 amount) external nonReentrant {
        // 检查 NFT 是否上架
        require(listedNFTs[tokenId].isListed, "NFT is not listed");
        // 检查支付金额是否正确
        require(amount == listedNFTs[tokenId].price, "Incorrect amount");

        address seller = listedNFTs[tokenId].seller;
        uint256 price = listedNFTs[tokenId].price;

        // 转移 ERC20 代币从买家到卖家
        require(tokenContract.transferFrom(msg.sender, seller, price), "Token transfer failed");

        // 转移 NFT 从卖家到买家
        nftContract.safeTransferFrom(seller, msg.sender, tokenId);

        // 取消上架
        listedNFTs[tokenId].isListed = false;

        emit NFTBought(tokenId, msg.sender, seller, price);
    }

    /**
     * @dev ERC1363 接收代币的回调函数
     * @param operator 操作人
     * @param from 发送者
     * @param amount 金额
     * @param data 附加数据（包含 tokenId）
     */
    function tokensReceived(
        address operator,
        address from,
        uint256 amount,
        bytes calldata data
    ) external override returns (bytes4) {
        // 检查调用者是否是代币合约
        require(msg.sender == address(tokenContract), "Not token contract");

        // 解析 data 中的 tokenId
        uint256 tokenId = abi.decode(data, (uint256));

        // 检查 NFT 是否上架
        require(listedNFTs[tokenId].isListed, "NFT is not listed");
        // 检查支付金额是否正确
        require(amount == listedNFTs[tokenId].price, "Incorrect amount");

        address seller = listedNFTs[tokenId].seller;
        uint256 price = listedNFTs[tokenId].price;

        // 转移 NFT 从卖家到买家
        nftContract.safeTransferFrom(seller, from, tokenId);

        // 取消上架
        listedNFTs[tokenId].isListed = false;

        emit NFTBought(tokenId, from, seller, price);

        return IERC1363Receiver.tokensReceived.selector;
    }

    /**
     * @dev 更新 NFT 合约地址（仅所有者）
     * @param _nftContract 新的 NFT 合约地址
     */
    function setNFTContract(address _nftContract) external onlyOwner {
        nftContract = IERC721(_nftContract);
    }

    /**
     * @dev 更新 ERC20 代币合约地址（仅所有者）
     * @param _tokenContract 新的 ERC20 代币合约地址
     */
    function setTokenContract(address _tokenContract) external onlyOwner {
        tokenContract = IERC20(_tokenContract);
    }
}

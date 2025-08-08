// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

contract CoinFlip2 {
    address public owner;
    uint256 public minBet;
    uint256 public maxBet;
    address public lastPlayer;
    uint256 private flipCounter;

    struct Stat {
        uint256 totalGames;
        uint256 wins;
    }

    mapping(address => Stat) public playerStats;

    event Flipped(address player, uint256 amount, bool guess, bool result, bool won);
    event Withdrawn(address to, uint256 amount);
    event DebugRandom(bytes32 hash, uint256 counter, bool result);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    constructor(uint256 _minBet, uint256 _maxBet) payable {
        owner = msg.sender;
        minBet = _minBet;
        maxBet = _maxBet;
        lastPlayer = address(0);
        flipCounter = 0;
    }

    function flip(bool guess) external payable {
        require(msg.value >= minBet && msg.value <= maxBet, "Invalid bet");
        require(address(this).balance >= msg.value * 2, "Insufficient prize pool");

        lastPlayer = msg.sender;
        flipCounter++;
        bytes32 hash = keccak256(abi.encodePacked(
            blockhash(block.number - 1),
            block.prevrandao,
            msg.sender,
            flipCounter,
            block.timestamp
        ));
        bool result = uint256(hash) % 2 == 0;

        emit DebugRandom(hash, flipCounter, result);

        bool won = guess == result;

        playerStats[msg.sender].totalGames++;
        if (won) {
            playerStats[msg.sender].wins++;
            payable(msg.sender).transfer(msg.value * 2);
        }

        emit Flipped(msg.sender, msg.value, guess, result, won);
    }

    function withdraw() external onlyOwner {
        uint256 amount = address(this).balance;
        payable(owner).transfer(amount);
        emit Withdrawn(owner, amount);
    }
}
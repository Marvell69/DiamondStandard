// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";

contract ERC20Facet {
    AppStorage internal s;

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    function erc20Name() external view returns (string memory) {
        return s.erc20Name;
    }

    function erc20Symbol() external view returns (string memory) {
        return s.erc20Symbol;
    }

    function erc20Decimals() external view returns (uint8) {
        return s.erc20Decimals;
    }

    function erc20TotalSupply() external view returns (uint256) {
        return s.erc20TotalSupply;
    }

    function erc20BalanceOf(address account) external view returns (uint256) {
        return s.erc20Balances[account];
    }

    function erc20Transfer(address to, uint256 amount) external returns (bool) {
        require(to != address(0), "ERC20: transfer to zero address");
        require(s.erc20Balances[msg.sender] >= amount, "Insufficient balance");
        s.erc20Balances[msg.sender] -= amount;
        s.erc20Balances[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function erc20Approve(address spender, uint256 amount) external returns (bool) {
        s.erc20Allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function erc20TransferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(to != address(0), "ERC20: transfer to zero address");
        require(s.erc20Balances[from] >= amount, "Insufficient balance");
        require(s.erc20Allowances[from][msg.sender] >= amount, "Insufficient allowance");
        s.erc20Balances[from] -= amount;
        s.erc20Balances[to] += amount;
        s.erc20Allowances[from][msg.sender] -= amount;
        emit Transfer(from, to, amount);
        return true;
    }

    function erc20Allowance(address owner, address spender) external view returns (uint256) {
        return s.erc20Allowances[owner][spender];
    }

    function erc20Mint(address to, uint256 amount) external {
        require(to != address(0), "ERC20: mint to zero address");
        s.erc20TotalSupply += amount;
        s.erc20Balances[to] += amount;
        emit Transfer(address(0), to, amount);
    }
}

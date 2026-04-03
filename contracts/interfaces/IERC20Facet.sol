// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface IERC20 {
    function erc20Name() external view returns (string memory);

    function erc20Symbol() external view returns (string memory);

    function erc20Decimals() external view returns (uint8);

    function erc20TotalSupply() external view returns (uint256);

    function erc20BalanceOf(address _owner) external view returns (uint256 balance);

    function erc20Transfer(address _to, uint256 _value) external returns (bool success);

    function erc20TransferFrom(address _from, address _to, uint256 _value) external returns (bool success);

    function erc20Approve(address _spender, uint256 _value) external returns (bool success);

    function erc20Allowance(address _owner, address _spender) external view returns (uint256 remaining);
}

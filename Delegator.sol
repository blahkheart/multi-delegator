// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @notice Multi Delegation Contract for DAO Governance
/// @author Julien Genestoux (original concept: https://github.com/unlock-protocol/unlock/pull/16173)
/// @custom:modified-by Danny Thomx (X:https://x.com/dannithomx | github: https://github.com/blahkheart)
import "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20VotesUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

// Custom Errors
error ZeroAddressDelegation();
error NoDelegationExists();
error InsufficientAllowance(uint256 available, uint256 required);

// Events
event DelegateVotingPower(address indexed owner, address indexed delegate, uint256 amount);
event UndelegateVotingPower(address indexed owner, address indexed delegate);

contract Delegate {
  constructor(address token, address to) {
    ERC20VotesUpgradeable(token).delegate(to); // Delegates to the specified address
    IERC20(token).approve(msg.sender, type(uint).max); // Approve the caller to get all the tokens
  }
}

contract MultiDelegator is ReentrancyGuard  {
  address public immutable TOKEN;
  mapping(address => mapping(address => Delegate)) public delegations;

  constructor(address token) {
    TOKEN = token;
  }

  function delegate(address to, uint amount) external nonReentrant {
    if (to == address(0)) revert ZeroAddressDelegation();
    if (address(delegations[msg.sender][to]) == address(0)) {
      // Deploy a new contract
      Delegate d = new Delegate(TOKEN, to);
      delegations[msg.sender][to] = d;
    }

    // Check allowance for the Delegator contract
    uint256 currentAllowance = IERC20(TOKEN).allowance(msg.sender, address(this));
    if (currentAllowance < amount) {
        revert InsufficientAllowance(currentAllowance, amount);
    }
    IERC20(TOKEN).transferFrom(
      msg.sender,
      address(delegations[msg.sender][to]),
      amount
    );
     emit DelegateVotingPower(msg.sender, to, amount);
  }

  function undelegate(address delegatee) external nonReentrant {
    if (address(delegations[msg.sender][delegatee]) == address(0)) revert NoDelegationExists();
    address delegationContract = address(delegations[msg.sender][delegatee]);
    IERC20(TOKEN).transferFrom(
      delegationContract,
      msg.sender,
      IERC20(TOKEN).balanceOf(delegationContract)
    );
    emit UndelegateVotingPower(msg.sender, delegatee);
  }

  /// @notice Get the Delegate contract address for a specific owner and delegatee
  /// @param owner The address of the token owner who delegated
  /// @param delegatee The address receiving the delegated voting power
  /// @return The address of the Delegate contract (address(0) if no delegation exists)
  function getDelegateContractAddress(address owner, address delegatee) external view returns (address) {
    return address(delegations[owner][delegatee]);
  }

  /// @notice Get the token balance currently delegated from owner to delegatee
  /// @param owner The address of the token owner who delegated
  /// @param delegatee The address receiving the delegated voting power
  /// @return The amount of tokens currently in the delegation (0 if no delegation exists or delegation is empty)
  function getDelegationBalance(address owner, address delegatee) external view returns (uint256) {
    address delegateContract = address(delegations[owner][delegatee]);
    if (delegateContract == address(0)) return 0;
    return IERC20(TOKEN).balanceOf(delegateContract);
  }

  /// @notice Get the voting power for a specific delegation
  /// @dev This returns the actual votes, accounting for the token's voting mechanism
  /// @param owner The address of the token owner who delegated
  /// @param delegatee The address receiving the delegated voting power
  /// @return The voting power of the delegatee (0 if no delegation exists)
  function getDelegationVotes(address owner, address delegatee) external view returns (uint256) {
    address delegateContract = address(delegations[owner][delegatee]);
    if (delegateContract == address(0)) return 0;
    return ERC20VotesUpgradeable(TOKEN).getVotes(delegatee);
  }
}
// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test, console} from "forge-std/Test.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";
import {ERC20Mock} from "@openzeppelin/contracts/mocks/token/ERC20Mock.sol";
import {IEntryPoint} from "lib/account-abstraction/contracts/interfaces/IEntryPoint.sol";
import {MinimalAccount} from "../src/ethereum/MinimalAccount.sol";
import {HelperConfig} from "../script/HelperConfig.s.sol";
import {DeployMinimal} from "../script/DeployMinimal.s.sol";
import {SendPackedUserOp, PackedUserOperation} from "../script/SendPackedUserOp.s.sol";

// You can unlock foundry wallets by vm.sign() but that does not work while writing tests

contract MinimalAccountTest is Test {
    using MessageHashUtils for bytes32;

    HelperConfig helperConfig;
    MinimalAccount deployedAccount;
    ERC20Mock public usdc;
    uint256 public constant INITIAL_BALANCE = 1e18;
    address randomUser = makeAddr("randomUser");
    SendPackedUserOp sendPackedUserOp;

    function setUp() public {
        DeployMinimal deployer = new DeployMinimal();
        (helperConfig, deployedAccount) = deployer.deployMinimal();
        usdc = new ERC20Mock();
        sendPackedUserOp = new SendPackedUserOp();
    }

    function testOwnerCanExecute() public {
        assertEq(usdc.balanceOf(address(deployedAccount)), 0);
        uint256 value = 0;
        address dest = address(usdc);
        bytes memory data = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(deployedAccount),
            INITIAL_BALANCE
        );
        vm.startPrank(deployedAccount.owner());
        deployedAccount.execute(dest, value, data);
        vm.stopPrank();
        assertEq(
            usdc.balanceOf(address(deployedAccount)),
            INITIAL_BALANCE,
            "Balance should be updated"
        );
    }

    function testNonOwnerCanNotExecute() public {
        assertEq(usdc.balanceOf(address(deployedAccount)), 0);
        uint256 value = 0;
        address dest = address(usdc);
        bytes memory data = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(deployedAccount),
            INITIAL_BALANCE
        );
        vm.prank(randomUser);
        vm.expectRevert(
            MinimalAccount.MinimalAccount__NotEntryPointOrOwner.selector
        );
        deployedAccount.execute(dest, value, data);
    }

    function testRecoverSignedOp() public {
        assertEq(usdc.balanceOf(address(deployedAccount)), 0);
        uint256 value = 0;
        address dest = address(usdc);
        bytes memory data = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(deployedAccount),
            INITIAL_BALANCE
        );

        bytes memory executeCallData = abi.encodeWithSelector(
            MinimalAccount.execute.selector,
            dest,
            value,
            data
        );

        PackedUserOperation memory userOp = sendPackedUserOp
            .generateUserOpertaion(
                executeCallData,
                helperConfig.getNetworkConfig(),
                address(deployedAccount)
            );
        bytes32 userOpHash = IEntryPoint(
            helperConfig.getNetworkConfig().entryPoint
        ).getUserOpHash(userOp);

        address actualSigner = ECDSA.recover(
            userOpHash.toEthSignedMessageHash(),
            userOp.signature
        );

        assertEq(
            actualSigner,
            deployedAccount.owner(),
            "Signer should be owner"
        );
    }

    function testValidateUserOps() public {
        assertEq(usdc.balanceOf(address(deployedAccount)), 0);
        uint256 value = 0;
        address dest = address(usdc);
        bytes memory data = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(deployedAccount),
            INITIAL_BALANCE
        );

        bytes memory executeCallData = abi.encodeWithSelector(
            MinimalAccount.execute.selector,
            dest,
            value,
            data
        );

        PackedUserOperation memory userOp = sendPackedUserOp
            .generateUserOpertaion(
                executeCallData,
                helperConfig.getNetworkConfig(),
                address(deployedAccount)
            );
        bytes32 userOpHash = IEntryPoint(
            helperConfig.getNetworkConfig().entryPoint
        ).getUserOpHash(userOp);

        uint256 missingAccountFunds = 1e18;
        vm.prank(helperConfig.getNetworkConfig().entryPoint);
        uint256 validationData = deployedAccount.validateUserOp(
            userOp,
            userOpHash,
            missingAccountFunds
        );
        assertEq(validationData, 0, "Validation should succeed");
    }

    function testEntryPointCanExecute() public {
        assertEq(usdc.balanceOf(address(deployedAccount)), 0);
        uint256 value = 0;
        address dest = address(usdc);
        bytes memory data = abi.encodeWithSelector(
            ERC20Mock.mint.selector,
            address(deployedAccount),
            INITIAL_BALANCE
        );

        bytes memory executeCallData = abi.encodeWithSelector(
            MinimalAccount.execute.selector,
            dest,
            value,
            data
        );

        PackedUserOperation memory userOp = sendPackedUserOp
            .generateUserOpertaion(
                executeCallData,
                helperConfig.getNetworkConfig(),
                address(deployedAccount)
            );

        vm.deal(address(deployedAccount), 1e18);

        PackedUserOperation[] memory signedUserOp = new PackedUserOperation[](
            1
        );
        signedUserOp[0] = userOp;
        IEntryPoint(helperConfig.getNetworkConfig().entryPoint).handleOps(
            signedUserOp,
            payable(randomUser)
        );

        assertEq(
            usdc.balanceOf(address(deployedAccount)),
            INITIAL_BALANCE,
            "Balance should be updated"
        );
    }
}

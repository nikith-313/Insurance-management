# Insurance-management
Insurance Smart Contract  This project implements a decentralized Insurance Management System using Solidity. The smart contract allows insurers to manage policies, accept premiums, and process claims on the Ethereum blockchain.
# Features
# Admin Functions

Admin Control: The deployer of the contract is the admin.

Add Insurers: Admin can add insurers to the system.

Remove Insurers: Admin can remove insurers from the system.

# Insurer Functions

Deposit Funds: Insurers can deposit Ether into the contract to fund claims.

Add Policy: Insurers can create insurance policies for policyholders.

Update Policy: Insurers can update an existing policy’s details such as premium, coverage, and duration.

Approve Claims: Approve submitted claims from policyholders.

Reject Claims: Reject claims and provide a note to the policyholder.

Pay Claims: Transfer approved claim amounts to policyholders.

View Policyholder Claims: Insurers can view claim details of any policyholder.

# Policyholder Functions

Pay Premium: Policyholders can pay the premium for their policy.

Submit Claim: Policyholders can submit a claim against their policy coverage.

Check Claim Updates: Policyholders can view insurer notes regarding their claims.

# Data Structures
# Policy

name – Name of the policy.

policy_holder – Address of the policyholder.

premium – Amount due for each premium.

amount_paid – Total premium paid so far.

coverage – Maximum claimable amount.

start_time – Policy start timestamp.

duration – Duration of the policy in months.

end_time – Policy end timestamp.

# Claim

claimRaiser – Address of the person submitting the claim.

reason – Reason for the claim.

claimAmount – Amount requested in the claim.

coverage – Coverage limit of the policy.

timeOfClaimRaise – Timestamp when the claim was raised.

amountPaid – Total premiums paid.

approve – Claim approval status.

insurerNote – Notes provided by the insurer.

paid – Whether the claim has been paid.

# Events

AddInsurer(address, string)

RemoveInsurer(address, string)

AddPolicy(address, string)

UpdatePolicy(address, string)

PremiumPaid(address, string)

ClaimSubmitted(address, string)

ApproveClaim(address, string)

RejectClaim(address, string)

PayClaim(address, string)

# Limitations / What This Contract Does NOT Do

Does not handle multiple policies per policyholder (only one policy per address).

Does not handle partial claim payments — full claim amount must be approved and paid at once.

Does not have automated premium payment scheduling or reminders.

Does not support dynamic insurance pricing based on risk.

Does not include external oracle integration for validating claims (e.g., accident verification).

Does not include advanced security features like reentrancy guards (ensure insurer deposits are carefully managed).

# Usage

Deploy the Contract

Deploy the Insurance contract. The deployer becomes the admin.

Admin Actions

Call addInsurer(address) to add insurers.

Call removeInsurer(address) to remove insurers.

# Insurer Actions

Call deposit() to add funds to the contract.

Call addPolicy(...) to create a policy for a policyholder.

Call updatePolicy(...) to modify policy details.

Call approveClaim(address) or rejectClaim(address) to manage claims.

Call payClaim(address) to pay approved claims.

# Policyholder Actions

Call payPremium() to pay the policy premium.

Call submitClaim(string, uint) to raise a claim.

Call getClaimUpdate() to view insurer notes.

# Security Considerations

Ensure insurers deposit sufficient funds before approving claims.

The contract does not use ReentrancyGuard, so careful Ether handling is necessary.

Only one active claim per policyholder is allowed.

Solidity Version

^0.8.30

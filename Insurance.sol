// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;
contract Insurance{
    address public admin;
    event AddInsurer(address indexed a,string b);
    event AddPolicy(address indexed a,string b);
    event UpdatePolicy(address indexed a,string b);
    event PremiumPaid(address indexed a,string b);
    event RemoveInsurer(address indexed a,string b);
    event ClaimSubmitted(address indexed a,string b);
    event PayClaim(address indexed a,string b);
    event ApproveClaim(address indexed a,string b);
    event RejectClaim(address indexed a,string b);
    constructor(){
        admin=msg.sender;
    }
    function getContractBalance() public view returns(uint){
        return address(this).balance;
    }
    modifier onlyAdmin(){
        require (msg.sender==admin,"Not an admin");
        _;
    }
    mapping(address=>bool) public Insurers;
    function addInsurer(address Insurer_address)public onlyAdmin{
        Insurers[Insurer_address]=true;
        emit AddInsurer(Insurer_address,"Insurer added");
    }
    function removeInsurer(address Insurer_address)public onlyAdmin{
        Insurers[Insurer_address]=false;
        emit RemoveInsurer(Insurer_address,"Insurer removed");
    }
    modifier onlyInsurer(){
        require(Insurers[msg.sender],"Not an insurer");
        _;
    }
    function deposit()public onlyInsurer payable{
        require(msg.value>0,"insuffiect funds");
    }
    //for one address one policy
    struct Policy{
        string name;
        address policy_holder;
        uint premium;
        uint amount_paid;
        uint coverage;
        uint start_time;
        uint duration;
        uint end_time;
    }
    mapping(address=>Policy) public policies;
    function addPolicy(string memory _name,address policy_holder_address,uint _premium,uint _amount_paid,uint _coverage,uint _duration_in_mnths) public onlyInsurer{
       policies[policy_holder_address]=Policy(_name,policy_holder_address,_premium,_amount_paid,_coverage,block.timestamp,_duration_in_mnths,block.timestamp+_duration_in_mnths*30 days);
       emit AddPolicy(policy_holder_address, "policy added");
    }
    function updatePolicy(address _policy_holder,uint _premium,uint _amount_paid,uint _coverage,uint duration_in_mnths) public onlyInsurer{
        Policy storage p = policies[_policy_holder];
        require(p.policy_holder !=address(0),"Policy does not exist");
        p.premium=_premium;
        p.amount_paid=_amount_paid;
        p.coverage=_coverage;
        p.start_time=block.timestamp;
        p.duration=duration_in_mnths;
        p.end_time=p.start_time+duration_in_mnths*30 days;
        emit UpdatePolicy(_policy_holder, "Policy updated");
    }
    function payPremium() public payable{
        Policy storage p=policies[msg.sender];
        require(p.policy_holder!=address(0),"Policy doesn't exist");
        require(msg.value==p.premium,"premium amount doesn't matched");
        require(block.timestamp<p.end_time);
        p.amount_paid+=msg.value;
        emit PremiumPaid(msg.sender, "premium paid");
    }
    struct Claim{
        address claimRaiser;
        string reason;
        uint claimAmount;
        uint coverage;
        uint timeOfClaimRaise;
        uint amountPaid;
        bool approve;
        string insurerNote;
        bool paid;
    }
    mapping(address=>Claim) public claims;
    function submitClaim(string memory _reason,uint _claimAmount) public {
        Policy storage p=policies[msg.sender];
        require(p.policy_holder!=address(0),"policy doesn't eixst");
         require(claims[msg.sender].claimRaiser == address(0) || claims[msg.sender].paid == true,"Active claim already exists");
        require(_claimAmount <= p.coverage, "Claim exceeds coverage limit");
        claims[msg.sender]=Claim(msg.sender,_reason,_claimAmount,p.coverage,block.timestamp,p.amount_paid,false,"",false);
        emit ClaimSubmitted(msg.sender,"Claim submitted");
    }
    function getClaims(address _address_of_policyholder) public view onlyInsurer returns (string memory reason,uint claimAmount, uint coverage, uint amountPaid,bool paid){
       Claim storage p=claims[_address_of_policyholder];
       return(p.reason,p.claimAmount,p.coverage,p.amountPaid,p.paid);
    }   
    function approveClaim(address _address_to_approve) public onlyInsurer{
        Claim storage p = claims[_address_to_approve];
        require(p.claimRaiser!=address(0),"No claim from this address");
        require(p.approve==false,"already approved");
        require(p.timeOfClaimRaise<policies[_address_to_approve].end_time,"Policy expired");
        require(p.claimAmount <= policies[_address_to_approve].coverage, "Claim exceeds coverage");
        p.approve=true;
        p.insurerNote="claim approved payment will be done soon !!";
        emit ApproveClaim(_address_to_approve, "claim approved");
    }
    function rejectClaim(address _address_to_reject) public onlyInsurer{
        Claim storage p = claims[_address_to_reject];
        require(p.claimRaiser!=address(0),"No claim from this address");
        p.approve=false;
        p.insurerNote="claim rejected contact Insurer !!";
        emit RejectClaim(_address_to_reject, "claim rejected");
    }
    function getClaimUpdate() public view returns(string memory){
        Claim storage p=claims[msg.sender];
        return p.insurerNote;
    }
    function payClaim(address _claimRaiser) public onlyInsurer{
        Claim storage k=claims[_claimRaiser];
        require(k.claimRaiser!=address(0),"no claim");
        require(k.approve==true,"This claim is not approved");
        require(k.paid==false,"Already paid claim");
        require(address(this).balance>=k.claimAmount,"insufficeint funds in insurer account");
        k.paid=true;
        (bool success,)=payable(k.claimRaiser).call{value: k.claimAmount}("");
        require (success,"payment failed...due to some reason");
        k.insurerNote="Payment completed";
        emit PayClaim(_claimRaiser, "payment done to policyholder");
    }
}

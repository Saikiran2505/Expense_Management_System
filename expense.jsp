<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Add Expense</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">

<style>
body { background: beige; font-family: 'Segoe UI', sans-serif; }
.expense-card { max-width:500px; margin:50px auto; padding:30px; background:#fff8e7; border-radius:12px; box-shadow:0 5px 15px rgba(0,0,0,0.1);}
h2 { text-align:center; color:#004d40; margin-bottom:20px;}
button { background-color:#004d40; color:white; }
button:hover { background-color:#00332c; }
.error { color:red; font-size:13px; margin-top:2px; }
</style>

</head>

<body>

<div class="container">
<div class="expense-card">

<h2>Add Expense</h2>

<%
String msg = request.getParameter("msg");
if(msg != null){
%>

<div id="successMsg" class="alert alert-success text-center">
<%= msg.replace("+"," ") %>
</div>

<%
}
%>

<form id="expenseForm" action="ExpenseServlet" method="post" onsubmit="return validateExpense()">

<div class="mb-3">
<label class="form-label">Date</label>
<input type="date" class="form-control" id="date" name="date" required>
<div id="dateError" class="error"></div>
</div>

<div class="mb-3">
<label class="form-label">Category</label>
<select id="category" class="form-select" name="category" required>
<option value="">-- Select --</option>
<option>Food</option>
<option>Transport</option>
<option>Utilities</option>
<option>Entertainment</option>
<option>Other</option>
</select>
<div id="categoryError" class="error"></div>
</div>

<div class="mb-3">
<label class="form-label">Amount</label>
<input type="number" class="form-control" id="amount" name="amount" min="0.01" step="0.01" required>
<div id="amountError" class="error"></div>
</div>



<div class="mb-3">
<label class="form-label">Payment Method</label>
<select id="payment" class="form-select" name="payment">
<option value="">-- Select --</option>
<option>Cash</option>
<option>Credit Card</option>
<option>Debit Card</option>
<option>UPI</option>
</select>
</div>

<div class="mb-3">
<label class="form-label">Notes</label>
<textarea class="form-control" id="notes" name="notes" rows="3"></textarea>
</div>

<div class="d-grid">
<button type="submit" class="btn">Save Expense</button>
</div>

</form>

</div>
</div>

<script>

function validateExpense(){

let valid=true;

const dateInput=document.getElementById("date");
const amountInput=document.getElementById("amount");
const categoryInput=document.getElementById("category");

const dateError=document.getElementById("dateError");
const amountError=document.getElementById("amountError");
const categoryError=document.getElementById("categoryError");

dateError.innerHTML="";
amountError.innerHTML="";
categoryError.innerHTML="";

const selectedDate=new Date(dateInput.value);
const today=new Date();

const sevenDaysAgo=new Date();
sevenDaysAgo.setDate(today.getDate()-7);

if(isNaN(selectedDate)){
dateError.innerHTML="Please select a date.";
valid=false;
}
else if(selectedDate>today){
dateError.innerHTML="Date cannot be in the future.";
valid=false;
}
else if(selectedDate<sevenDaysAgo){
dateError.innerHTML="Date cannot be older than 7 days.";
valid=false;
}

const amount=parseFloat(amountInput.value);

if(isNaN(amount)||amount<=0){
amountError.innerHTML="Enter valid positive amount.";
valid=false;
}

if(categoryInput.value===""){
categoryError.innerHTML="Please select a category.";
valid=false;
}

return valid;

}


// auto hide success message and reset form
window.onload=function(){

const msgBox=document.getElementById("successMsg");

if(msgBox){

setTimeout(function(){
msgBox.style.display="none";
},3000);

document.getElementById("expenseForm").reset();

window.history.replaceState({}, document.title, "expense.jsp");

}

}

</script>

</body>
</html>
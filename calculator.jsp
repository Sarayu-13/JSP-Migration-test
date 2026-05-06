<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String result = "";
    String expression = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        expression = request.getParameter("expression");
        String action = request.getParameter("action");

        if (expression == null) expression = "";

        if ("calculate".equals(action)) {
            try {
                // Evaluate the expression
                result = String.valueOf(evaluate(expression));
            } catch (Exception e) {
                result = "Error";
            }
        }
    }

    String bs = String.valueOf((char) 92);
    String dq = String.valueOf((char) 34);
    String exprJs   = expression.replace(bs, bs + bs).replace(dq, bs + dq);
    String resultJs = result.replace(bs, bs + bs).replace(dq, bs + dq);
%>
<%!
    private double evaluate(String expr) {
        expr = expr.trim();
        // Find last + or - (not inside parentheses)
        int i = expr.length() - 1;
        int depth = 0;
        while (i >= 0) {
            char c = expr.charAt(i);
            if (c == ')') depth++;
            else if (c == '(') depth--;
            else if (depth == 0 && (c == '+' || c == '-') && i > 0) {
                double left = evaluate(expr.substring(0, i));
                double right = evaluate(expr.substring(i + 1));
                return c == '+' ? left + right : left - right;
            }
            i--;
        }
        // Find last * or /
        i = expr.length() - 1;
        depth = 0;
        while (i >= 0) {
            char c = expr.charAt(i);
            if (c == ')') depth++;
            else if (c == '(') depth--;
            else if (depth == 0 && (c == '*' || c == '/')) {
                double left = evaluate(expr.substring(0, i));
                double right = evaluate(expr.substring(i + 1));
                if (c == '/') {
                    if (right == 0) throw new ArithmeticException("Division by zero");
                    return left / right;
                }
                return left * right;
            }
            i--;
        }
        // Handle parentheses
        if (expr.startsWith("(") && expr.endsWith(")")) {
            return evaluate(expr.substring(1, expr.length() - 1));
        }
        // Handle percentage
        if (expr.endsWith("%")) {
            return Double.parseDouble(expr.substring(0, expr.length() - 1)) / 100.0;
        }
        // Handle unary minus
        if (expr.startsWith("-")) {
            return -evaluate(expr.substring(1));
        }
        return Double.parseDouble(expr);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Calculator</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .calculator {
            background: #1e1e2e;
            border-radius: 24px;
            padding: 24px;
            width: 340px;
            box-shadow: 0 25px 60px rgba(0, 0, 0, 0.5),
                        0 0 0 1px rgba(255, 255, 255, 0.05);
        }

        .display {
            background: #12121f;
            border-radius: 16px;
            padding: 20px 24px;
            margin-bottom: 20px;
            min-height: 110px;
            display: flex;
            flex-direction: column;
            justify-content: flex-end;
            align-items: flex-end;
            overflow: hidden;
        }

        .display .expression {
            color: #6c7086;
            font-size: 14px;
            margin-bottom: 8px;
            min-height: 20px;
            word-break: break-all;
            text-align: right;
        }

        .display .current {
            color: #cdd6f4;
            font-size: 36px;
            font-weight: 300;
            word-break: break-all;
            text-align: right;
            line-height: 1.2;
        }

        .display .current.result {
            color: #89b4fa;
        }

        .buttons {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 12px;
        }

        button {
            border: none;
            border-radius: 14px;
            font-size: 20px;
            font-weight: 500;
            height: 68px;
            cursor: pointer;
            transition: all 0.15s ease;
            outline: none;
        }

        button:active {
            transform: scale(0.94);
        }

        /* Number buttons */
        .btn-number {
            background: #313244;
            color: #cdd6f4;
        }

        .btn-number:hover {
            background: #45475a;
        }

        /* Operator buttons */
        .btn-operator {
            background: #3b3b57;
            color: #89b4fa;
        }

        .btn-operator:hover {
            background: #45475a;
        }

        /* Function buttons (AC, +/-, %) */
        .btn-function {
            background: #494960;
            color: #cba6f7;
        }

        .btn-function:hover {
            background: #585876;
        }

        /* Equals button */
        .btn-equals {
            background: linear-gradient(135deg, #89b4fa, #74c7ec);
            color: #1e1e2e;
            font-weight: 700;
        }

        .btn-equals:hover {
            background: linear-gradient(135deg, #9bc5fb, #85d3f3);
            box-shadow: 0 4px 20px rgba(137, 180, 250, 0.35);
        }

        /* Zero button spans 2 columns */
        .btn-zero {
            grid-column: span 2;
        }
    </style>
</head>
<body>

<form method="post" action="calculator.jsp" id="calcForm">
    <input type="hidden" name="expression" id="expression" value="<%= expression %>">
    <input type="hidden" name="action" id="action" value="">

    <div class="calculator">
        <div class="display">
            <div class="expression" id="exprDisplay"><%= expression.isEmpty() ? "&nbsp;" : expression %></div>
            <div class="current <%= result.isEmpty() ? "" : "result" %>" id="currentDisplay">
                <%= result.isEmpty() ? (expression.isEmpty() ? "0" : expression) : result %>
            </div>
        </div>

        <div class="buttons">
            <!-- Row 1 -->
            <button type="button" class="btn-function" onclick="clearAll()">AC</button>
            <button type="button" class="btn-function" onclick="toggleSign()">+/-</button>
            <button type="button" class="btn-function" onclick="appendChar('%')">%</button>
            <button type="button" class="btn-operator" onclick="appendChar('/')">&#247;</button>

            <!-- Row 2 -->
            <button type="button" class="btn-number" onclick="appendChar('7')">7</button>
            <button type="button" class="btn-number" onclick="appendChar('8')">8</button>
            <button type="button" class="btn-number" onclick="appendChar('9')">9</button>
            <button type="button" class="btn-operator" onclick="appendChar('*')">&#215;</button>

            <!-- Row 3 -->
            <button type="button" class="btn-number" onclick="appendChar('4')">4</button>
            <button type="button" class="btn-number" onclick="appendChar('5')">5</button>
            <button type="button" class="btn-number" onclick="appendChar('6')">6</button>
            <button type="button" class="btn-operator" onclick="appendChar('-')">&#8722;</button>

            <!-- Row 4 -->
            <button type="button" class="btn-number" onclick="appendChar('1')">1</button>
            <button type="button" class="btn-number" onclick="appendChar('2')">2</button>
            <button type="button" class="btn-number" onclick="appendChar('3')">3</button>
            <button type="button" class="btn-operator" onclick="appendChar('+')">+</button>

            <!-- Row 5 -->
            <button type="button" class="btn-number btn-zero" onclick="appendChar('0')">0</button>
            <button type="button" class="btn-number" onclick="appendChar('.')">.</button>
            <button type="submit" class="btn-equals" onclick="submitCalc()">=</button>
        </div>
    </div>
</form>

<script>
    var expr = "<%= exprJs %>";
    var lastResult = "<%= resultJs %>";
    var justCalculated = lastResult !== "";

    function updateDisplay() {
        document.getElementById('exprDisplay').textContent = expr || '\u00a0';
        document.getElementById('currentDisplay').textContent = expr || '0';
        document.getElementById('currentDisplay').classList.remove('result');
    }

    function appendChar(ch) {
        // If just calculated, start fresh for operators, replace for numbers
        if (justCalculated) {
            if (['+', '-', '*', '/'].includes(ch)) {
                expr = lastResult + ch;
            } else {
                expr = ch;
            }
            justCalculated = false;
        } else {
            expr += ch;
        }
        updateDisplay();
    }

    function clearAll() {
        expr = '';
        lastResult = '';
        justCalculated = false;
        document.getElementById('exprDisplay').innerHTML = '&nbsp;';
        document.getElementById('currentDisplay').textContent = '0';
        document.getElementById('currentDisplay').classList.remove('result');
    }

    function toggleSign() {
        if (expr === '' || expr === '0') return;
        if (expr.startsWith('-')) {
            expr = expr.substring(1);
        } else {
            expr = '-' + expr;
        }
        updateDisplay();
    }

    function submitCalc() {
        document.getElementById('expression').value = expr;
        document.getElementById('action').value = 'calculate';
    }

    // Keyboard support
    document.addEventListener('keydown', function(e) {
        if (e.key >= '0' && e.key <= '9') appendChar(e.key);
        else if (e.key === '+') appendChar('+');
        else if (e.key === '-') appendChar('-');
        else if (e.key === '*') appendChar('*');
        else if (e.key === '/') { e.preventDefault(); appendChar('/'); }
        else if (e.key === '.') appendChar('.');
        else if (e.key === '%') appendChar('%');
        else if (e.key === 'Enter' || e.key === '=') {
            submitCalc();
            document.getElementById('calcForm').submit();
        } else if (e.key === 'Backspace') {
            expr = expr.slice(0, -1);
            updateDisplay();
        } else if (e.key === 'Escape') clearAll();
    });

    // Show result styling on load if there's a result
    if (lastResult !== '') {
        document.getElementById('currentDisplay').textContent = lastResult;
        document.getElementById('currentDisplay').classList.add('result');
        document.getElementById('exprDisplay').textContent = expr || '\u00a0';
    }
</script>

</body>
</html>

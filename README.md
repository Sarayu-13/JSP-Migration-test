# JSP Calculator

A simple calculator web application built with JSP (JavaServer Pages).

## Features

- Basic arithmetic: addition, subtraction, multiplication, division
- Percentage and sign toggle (+/-)
- Keyboard support
- Server-side expression evaluation

## Requirements

- Java JDK 8+
- Apache Tomcat 9+

## Setup & Run

1. Download and extract [Apache Tomcat](https://tomcat.apache.org/download-10.cgi)
2. Copy `calculator.jsp` into `<tomcat>/webapps/calculator/`
3. Start Tomcat:
   ```
   cd <tomcat>/bin
   startup.bat
   ```
4. Open in browser:
   ```
   http://localhost:8080/calculator/calculator.jsp
   ```

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `0–9` | Input digit |
| `+ - * /` | Operators |
| `Enter` or `=` | Calculate |
| `Backspace` | Delete last character |
| `Escape` | Clear all |

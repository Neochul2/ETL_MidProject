<%-- Updated at: 2026-05-22 15:15 --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>ETL Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <style>
        body { padding-top: 50px; background-color: #f8f9fa; }
        .container { max-width: 1540px; }
        .card { margin-bottom: 20px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        .table-responsive { max-height: 560px; overflow: auto; }
        #statusArea { font-weight: bold; margin-bottom: 15px; min-height: 24px; }

        .data-table {
            min-width: 1450px;
            table-layout: fixed;
            font-size: 14px;
            vertical-align: middle;
        }

        .data-table th {
            white-space: normal;
            word-break: keep-all;
            overflow-wrap: anywhere;
            text-align: center;
            vertical-align: middle;
            padding: 12px 10px;
            font-weight: 700;
        }

        .data-table td {
            vertical-align: middle;
            padding: 11px 10px;
            line-height: 1.45;
            word-break: keep-all;
            overflow-wrap: normal;
        }

        .data-table .col-id { width: 105px; text-align: center; }
        .data-table .col-first-name { width: 105px; }
        .data-table .col-last-name { width: 110px; }
        .data-table .col-name { width: 145px; }
        .data-table .col-age { width: 70px; text-align: center; }
        .data-table .col-dept { width: 125px; }
        .data-table .col-dept-region { width: 155px; }
        .data-table .col-region { width: 110px; }
        .data-table .col-status { width: 105px; text-align: center; }
        .data-table .col-date { width: 115px; text-align: center; }
        .data-table .col-salary { width: 120px; text-align: right; }
        .data-table .col-email { width: 265px; }
        .data-table .col-phone { width: 150px; text-align: center; }
        .data-table .col-performance { width: 150px; text-align: center; }
        .data-table .col-grade { width: 95px; text-align: center; }
        .data-table .col-remote { width: 115px; text-align: center; }

        #employeeSearchTable {
            min-width: 1420px;
            font-size: 16px;
        }
    </style>
</head>
<body>

<div class="container">
    <h2 class="mb-4 text-center">ETL Dashboard</h2>

    <div class="card">
        <div class="card-body text-center">
            <h5 class="card-title">Control Panel</h5>
            <div class="d-grid gap-2 d-md-block mb-3">
                <button onclick="runETL()" class="btn btn-primary">FastAPI 정제 실행</button>
                <button onclick="loadData('raw')" class="btn btn-secondary">정제 전 데이터 보기 (PG)</button>
                <button onclick="loadData('clean')" class="btn btn-success">정제 후 데이터 보기 (MySQL)</button>
                <button onclick="loadData('summary')" class="btn btn-info">부서별 총급여합 (MySQL)</button>
            </div>

            <div class="row justify-content-center">
                <div class="col-md-6">
                    <div class="input-group">
                        <span class="input-group-text">사번 검색</span>
                        <input type="text" id="searchId" class="form-control" placeholder="사번 입력 (예: EMP1000)">
                        <button class="btn btn-success" type="button" onclick="searchEmployee()">조회하기</button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div id="statusArea" class="text-muted text-center"></div>

    <div class="card" id="resultCard" style="display:none;">
        <div class="card-header bg-dark text-white">
            <span id="tableTitle">Data View</span>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover table-striped table-bordered data-table" id="resultTable">
                    <thead class="table-dark"><tr id="tableHeader"></tr></thead>
                    <tbody id="tableBody"></tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="card" id="employeeSearchCard" style="display:none;">
        <div class="card-header bg-success text-white">
            <span id="employeeSearchTitle">사번 조회 결과</span>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover table-striped table-bordered data-table" id="employeeSearchTable">
                    <thead class="table-success"><tr id="employeeSearchHeader"></tr></thead>
                    <tbody id="employeeSearchBody"></tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<script>
    var ctx = "<%=request.getContextPath()%>";

    function runETL() {
        $("#statusArea").removeClass("text-muted text-danger text-success").addClass("text-primary").text("ETL 프로세스 진행 중(FastAPI 호출)...");
        $.get(ctx + "/run-etl", function(data) {
            var msg = data.message || data.etl_status;
            $("#statusArea").removeClass("text-primary").addClass("text-success").text("상태: ETL 완료 (" + msg + ")");
            alert("ETL 결과: " + msg);
        }).fail(function() {
            $("#statusArea").removeClass("text-primary text-success").addClass("text-danger").text("상태: ETL 실패");
            alert("ETL 요청 실패");
        });
    }

    function loadData(type) {
        var title = "";
        if(type === "raw") title = "정제 전 데이터(PostgreSQL - employee_raw)";
        else if(type === "clean") title = "정제 후 데이터(MySQL - employee_clean)";
        else if(type === "summary") title = "부서별 급여 요약(MySQL - employee_department_summary)";

        $("#statusArea").text(title + " 로딩 중...");

        $.get(ctx + "/data/" + type, function(data) {
            $("#resultCard").show();
            $("#tableTitle").text(title);
            $("#statusArea").text("");
            renderTable(data, "#tableHeader", "#tableBody");
        }).fail(function() {
            alert("데이터 로드 실패");
        });
    }

    function searchEmployee() {
        var id = $.trim($("#searchId").val());
        if(!id) {
            alert("사번을 입력하세요.");
            return;
        }

        $("#statusArea").text("사번 [" + id + "] 검색 중...");

        $.get(ctx + "/data/clean/search", { id: id }, function(data) {
            $("#employeeSearchCard").show();
            $("#employeeSearchTitle").text("사번 조회 결과: " + id);
            $("#statusArea").text("");
            renderTable(data, "#employeeSearchHeader", "#employeeSearchBody");
        }).fail(function() {
            alert("검색 실패");
        });
    }

    function renderTable(data, headerSelector, bodySelector) {
        if(!data || data.length === 0) {
            $(headerSelector).html("");
            $(bodySelector).html("<tr><td class='text-center' colspan='100'>데이터가 없습니다.</td></tr>");
            return;
        }

        var keys = Object.keys(data[0]);
        var headerHtml = "";
        for(var i = 0; i < keys.length; i++) {
            var columnClass = getColumnClass(keys[i]);
            headerHtml += "<th class='" + columnClass + "'>" + escapeHtml(keys[i]) + "</th>";
        }
        $(headerSelector).html(headerHtml);

        var bodyHtml = "";
        for(var rowIndex = 0; rowIndex < data.length; rowIndex++) {
            bodyHtml += "<tr>";
            for(var keyIndex = 0; keyIndex < keys.length; keyIndex++) {
                var key = keys[keyIndex];
                var val = formatValue(key, data[rowIndex][key]);
                bodyHtml += "<td class='" + getColumnClass(key) + "'>" + escapeHtml(val) + "</td>";
            }
            bodyHtml += "</tr>";
        }
        $(bodySelector).html(bodyHtml);
    }

    function getColumnClass(key) {
        var classMap = {
            "employee_id": "col-id",
            "first_name": "col-first-name",
            "last_name": "col-last-name",
            "age": "col-age",
            "department_region": "col-dept-region",
            "status": "col-status",
            "join_date": "col-date",
            "salary": "col-salary",
            "email": "col-email",
            "phone": "col-phone",
            "performance_score": "col-performance",
            "remote_work": "col-remote",
            "\uC0AC\uBC88": "col-id",
            "\uC774\uB984": "col-name",
            "\uB098\uC774": "col-age",
            "\uBD80\uC11C": "col-dept",
            "\uC9C0\uC5ED": "col-region",
            "\uC7AC\uC9C1\uC0C1\uD0DC": "col-status",
            "\uC785\uC0AC\uC77C": "col-date",
            "\uAE09\uC5EC": "col-salary",
            "\uC774\uBA54\uC77C": "col-email",
            "\uC804\uD654\uBC88\uD638": "col-phone",
            "\uC131\uACFC\uB4F1\uAE09": "col-grade",
            "\uC7AC\uD0DD\uADFC\uBB34": "col-remote"
        };
        return classMap[key] || "";
    }

    function formatValue(key, val) {
        if(val === null || val === undefined) return "null";
        if(val === "") return "";
        if((key === "\uAE09\uC5EC" || key === "salary") && !isNaN(val)) {
            return Number(val).toLocaleString("ko-KR", { maximumFractionDigits: 2 });
        }
        return String(val);
    }

    function escapeHtml(value) {
        return String(value)
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#039;");
    }
</script>
</body>
</html>

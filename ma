<!DOCTYPE html>
<html lang="zh-TW">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>複利效果計算機</title>
    
    <!-- PWA 相關標籤 -->
    <link rel="manifest" href="manifest.json">
    <meta name="theme-color" content="#3b82f6">
    <meta name="mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <meta name="apple-mobile-web-app-title" content="複利計算">
    <link rel="apple-touch-icon" href="https://cdn-icons-png.flaticon.com/512/2654/2654516.png">

    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Noto+Sans+TC:wght@400;500;700&display=swap');
        body {
            font-family: 'Noto+Sans+TC', sans-serif;
            background-color: #f8fafc;
            -webkit-tap-highlight-color: transparent;
        }
        .input-group:focus-within label {
            color: #3b82f6;
        }
        .card {
            background: white;
            border-radius: 1rem;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
        }
        /* 針對 PWA 啟動後的顯示優化 */
        @media all and (display-mode: standalone) {
            body { padding-top: env(safe-area-inset-top); }
        }
    </style>
</head>
<body class="p-4 md:p-8">
    <div class="max-w-4xl mx-auto">
        <header class="text-center mb-10">
            <h1 class="text-3xl font-bold text-gray-800 mb-2">複利效果計算機</h1>
            <p class="text-gray-600">輸入您的投資計畫，看看時間帶來的財富魔法</p>
        </header>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-8">
            <!-- 輸入面板 -->
            <div class="md:col-span-1 space-y-6">
                <div class="card p-6">
                    <h2 class="text-xl font-semibold mb-4 text-gray-700 border-b pb-2">參數設定</h2>
                    
                    <div class="space-y-4">
                        <div class="input-group">
                            <label for="principal" class="block text-sm font-medium text-gray-600 mb-1">本金 (基數)</label>
                            <input type="number" id="principal" value="100000" step="0.01" class="w-full p-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none transition">
                        </div>

                        <div class="input-group">
                            <label for="rate" class="block text-sm font-medium text-gray-600 mb-1">年利率 (%)</label>
                            <input type="number" id="rate" value="5" step="0.01" class="w-full p-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none transition">
                        </div>

                        <div class="input-group">
                            <label for="years" class="block text-sm font-medium text-gray-600 mb-1">複利年限 (年)</label>
                            <input type="number" id="years" value="10" class="w-full p-2 border border-gray-300 rounded-md focus:ring-2 focus:ring-blue-500 focus:border-transparent outline-none transition">
                        </div>

                        <div class="pt-4">
                            <button id="calculateBtn" class="w-full bg-blue-600 hover:bg-blue-700 text-white font-bold py-3 px-4 rounded-lg transition duration-200 transform hover:scale-[1.02] active:scale-[0.98]">
                                立即計算
                            </button>
                        </div>
                    </div>
                </div>

                <!-- 快速統計 -->
                <div class="card p-6 bg-blue-50 border border-blue-100">
                    <h3 class="text-lg font-semibold text-blue-800 mb-2">計算結果摘要</h3>
                    <div class="space-y-2">
                        <div class="flex flex-col mb-2">
                            <span class="text-gray-600 text-sm">最終總價值:</span>
                            <span id="summaryResult" class="font-bold text-blue-700 text-2xl">$0.00</span>
                        </div>
                        <div class="flex justify-between items-center border-t pt-2">
                            <span class="text-gray-600">總獲利:</span>
                            <span id="summaryProfit" class="font-bold text-green-600">$0.00</span>
                        </div>
                        <div class="flex justify-between items-center">
                            <span class="text-gray-600">資產倍數:</span>
                            <span id="summaryMultiplier" class="font-bold text-gray-700">0.00 x</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 圖表與詳細資料 -->
            <div class="md:col-span-2 space-y-6">
                <div class="card p-6 h-full">
                    <h2 class="text-xl font-semibold mb-4 text-gray-700">資產成長趨勢</h2>
                    <div class="relative h-[300px] w-full">
                        <canvas id="growthChart"></canvas>
                    </div>
                    
                    <div class="mt-8">
                        <h2 class="text-xl font-semibold mb-4 text-gray-700 text-sm md:text-xl">年度明細表 (精確至 2 位小數)</h2>
                        <div class="overflow-x-auto">
                            <table class="w-full text-left border-collapse">
                                <thead>
                                    <tr class="bg-gray-50">
                                        <th class="p-3 border-b text-gray-600 font-medium text-center">年度</th>
                                        <th class="p-3 border-b text-gray-600 font-medium text-right">期末總額</th>
                                    </tr>
                                </thead>
                                <tbody id="detailsTableBody">
                                    <!-- 資料由 JS 動態插入 -->
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <footer class="mt-12 text-center text-gray-500 text-sm pb-10">
            <p>※ 本計算結果精確至小數點下 2 位，僅供試算參考。</p>
            <p>複利公式：A = P(1 + r)^n</p>
        </footer>
    </div>

    <!-- 離線通知提示盒 -->
    <div id="offlineToast" class="fixed bottom-5 left-1/2 -translate-x-1/2 bg-gray-800 text-white px-6 py-3 rounded-full shadow-2xl z-50 transition-opacity opacity-0 pointer-events-none text-sm">
        應用程式已可離線使用
    </div>

    <script>
        let growthChart = null;

        function formatCurrency(value) {
            return new Intl.NumberFormat('zh-TW', { 
                style: 'currency', 
                currency: 'TWD', 
                minimumFractionDigits: 2, 
                maximumFractionDigits: 2 
            }).format(value);
        }

        function calculateCompoundInterest() {
            const principal = parseFloat(document.getElementById('principal').value) || 0;
            const rate = (parseFloat(document.getElementById('rate').value) || 0) / 100;
            const years = parseInt(document.getElementById('years').value) || 0;

            if (years > 100) {
                showToast("請輸入 100 年以內的年限。");
                return;
            }

            let currentAmount = principal;
            const labels = [];
            const data = [];
            const tableRows = [];

            labels.push('第 0 年');
            data.push(principal.toFixed(2));

            for (let i = 1; i <= years; i++) {
                const startAmount = currentAmount;
                const interest = currentAmount * rate;
                currentAmount += interest;

                labels.push(`第 ${i} 年`);
                data.push(currentAmount.toFixed(2));

                if (i <= 50 || i === years) { 
                    tableRows.push(`
                        <tr class="hover:bg-gray-50 transition text-sm">
                            <td class="p-3 border-b text-center text-gray-500">${i}</td>
                            <td class="p-3 border-b text-right font-mono font-bold text-gray-700">${formatCurrency(currentAmount)}</td>
                        </tr>
                    `);
                } else if (i === 51) {
                    tableRows.push(`<tr><td colspan="2" class="p-2 text-center text-gray-400 bg-gray-50 italic">... 略過中間 ...</td></tr>`);
                }
            }

            document.getElementById('summaryResult').textContent = formatCurrency(currentAmount);
            document.getElementById('summaryProfit').textContent = formatCurrency(currentAmount - principal);
            document.getElementById('summaryMultiplier').textContent = (currentAmount / (principal || 1)).toFixed(2) + ' x';
            document.getElementById('detailsTableBody').innerHTML = tableRows.join('');

            updateChart(labels, data, years);
        }

        function updateChart(labels, data, yearsCount) {
            const ctx = document.getElementById('growthChart').getContext('2d');
            if (growthChart) growthChart.destroy();

            growthChart = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [{
                        label: '帳戶總價值',
                        data: data,
                        borderColor: '#3b82f6',
                        backgroundColor: 'rgba(59, 130, 246, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.3,
                        pointRadius: yearsCount > 40 ? 0 : 3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } },
                    scales: {
                        y: { ticks: { callback: v => v >= 10000 ? (v/10000).toFixed(1) + '萬' : v.toFixed(0) } }
                    }
                }
            });
        }

        function showToast(msg) {
            const toast = document.getElementById('offlineToast');
            toast.innerText = msg;
            toast.classList.remove('opacity-0', 'pointer-events-none');
            setTimeout(() => toast.classList.add('opacity-0', 'pointer-events-none'), 3000);
        }

        // 註冊 Service Worker
        if ('serviceWorker' in navigator) {
            window.addEventListener('load', () => {
                navigator.serviceWorker.register('sw.js').then(registration => {
                    console.log('SW registered: ', registration);
                }).catch(registrationError => {
                    console.log('SW registration failed: ', registrationError);
                });
            });
        }

        document.getElementById('calculateBtn').addEventListener('click', calculateCompoundInterest);
        window.onload = calculateCompoundInterest;
    </script>
</body>
</html>

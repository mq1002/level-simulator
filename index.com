<!DOCTYPE html>
<html lang="zh">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no" />
    <title>等级模拟器 · Alpha 5.8.0</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; user-select: none; -webkit-tap-highlight-color: transparent; }
        body {
            min-height: 100vh; display: flex; justify-content: center; align-items: center;
            background: #0a0c16; font-family: 'Segoe UI', system-ui, sans-serif; padding: 16px;
            overflow-x: hidden;
        }
        .container {
            background: #141a2b; border-radius: 48px; padding: 24px 20px 28px;
            max-width: 480px; width: 100%; box-shadow: 0 20px 60px rgba(0, 0, 0, 0.9); text-align: center;
            position: relative;
        }
        h1 { color: #d6dfee; font-weight: 300; font-size: 20px; letter-spacing: 3px; }
        .sub { color: #7b88a8; font-size: 11px; margin-bottom: 12px; }
        
        @keyframes floatUp { 0% { opacity: 1; transform: translateY(0) scale(1); } 100% { opacity: 0; transform: translateY(-50px) scale(1.2); } }
        .float-text { position: absolute; color: #f5d742; font-weight: bold; font-size: 16px; pointer-events: none; animation: floatUp 0.8s ease-out forwards; z-index: 100; text-shadow: 0 2px 4px rgba(0,0,0,0.8); }

        @keyframes shake { 0%, 100% { transform: translateX(0); } 25% { transform: translateX(-4px); } 75% { transform: translateX(4px); } }
        .shake { animation: shake 0.3s ease-in-out; border-color: #ff4444 !important; }

        .level-box { background: #0f1422; border-radius: 60px; padding: 10px 12px 8px; margin-bottom: 10px; box-shadow: inset 0 4px 6px rgba(0, 0, 0, 0.6); position: relative; }
        .level-number { font-size: 46px; font-weight: 800; color: #f7e9d2; line-height: 1; text-shadow: 0 3px 0 #0b0e18; word-break: break-all; }
        .level-label { color: #8d9bc0; font-size: 11px; letter-spacing: 2px; }
        
        .exp-bar-wrap { background: #0b0f1b; border-radius: 30px; height: 10px; margin: 10px 0 6px; box-shadow: inset 0 2px 4px rgba(0, 0, 0, 0.7); overflow: hidden; }
        .exp-bar { height: 100%; width: 0%; background: linear-gradient(90deg, #b8a5e0, #d4bfff); border-radius: 30px; transition: width 0.1s linear; }
        .exp-text { display: flex; justify-content: space-between; color: #b2bfda; font-size: 12px; font-weight: 500; }
        .exp-text span:last-child { color: #d4c9b0; }
        
        .btn-primary { background: #2d3657; border: none; border-radius: 80px; padding: 14px 12px; width: 100%; font-size: 22px; font-weight: 700; color: #f5edd8; cursor: pointer; box-shadow: 0 6px 0 #12182b; transition: transform 0.05s; margin: 8px 0 4px; position: relative; overflow: hidden; }
        .btn-primary:active { transform: translateY(4px); box-shadow: 0 2px 0 #12182b; }
        .click-range-info { font-size: 13px; font-weight: 400; color: #b2bfda; margin-top: 2px; pointer-events: none; }
        
        .upgrade-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin: 10px 0; }
        .upgrade-card { background: #101626; border-radius: 24px; padding: 12px 10px 14px; border: 1px solid #232d48; text-align: center; transition: border-color 0.2s; }
        .upgrade-card .label { color: #8d9bc0; font-size: 11px; letter-spacing: 1px; }
        .upgrade-card .value { color: #f5edd8; font-size: 20px; font-weight: 700; margin: 2px 0; word-break: break-all; }
        .upgrade-card .req { color: #7b88a8; font-size: 11px; }
        .upgrade-card .req .highlight { color: #f5d742; }
        
        .btn-upgrade { background: #2a3455; border: none; border-radius: 30px; padding: 6px 16px; font-size: 13px; font-weight: 700; color: #f5edd8; cursor: pointer; box-shadow: 0 4px 0 #12182b; transition: all 0.05s; margin-top: 6px; width: 100%; }
        .btn-upgrade:active { transform: translateY(3px); box-shadow: 0 1px 0 #12182b; }
        .btn-upgrade.disabled { opacity: 0.5; transform: translateY(3px); box-shadow: 0 1px 0 #12182b; filter: grayscale(0.5); cursor: not-allowed; }
        
        .divider { height: 2px; background: linear-gradient(90deg, transparent, #4a6a9f, #8db4ff, #4a6a9f, transparent); margin: 16px 0; border-radius: 2px; }
        .rebirth-section { margin: 8px 0 12px; }
        .btn-rebirth { background: linear-gradient(135deg, #2a1a0a, #3a2a1a); border: 2px solid #b8860b; border-radius: 80px; padding: 16px 12px; width: 100%; font-size: 24px; font-weight: 800; color: #f5d742; cursor: pointer; box-shadow: 0 6px 0 #1a1000; transition: all 0.08s; letter-spacing: 3px; }
        .btn-rebirth:active { transform: translateY(4px); box-shadow: 0 2px 0 #1a1000; }
        .btn-rebirth.disabled { opacity: 0.4; filter: grayscale(0.8); cursor: not-allowed; transform: translateY(4px); box-shadow: 0 2px 0 #1a1000; }
        
        .info-grid { display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 6px; margin-top: 12px; }
        .info-item { background: #101626; padding: 6px 4px; border-radius: 20px; box-shadow: inset 0 2px 4px rgba(0, 0, 0, 0.4); color: #9aa9cc; font-size: 11px; }
        .info-item strong { display: block; color: #e4dcc8; font-size: 16px; font-weight: 700; word-break: break-all; }
        
        .toolbar { display: flex; justify-content: center; gap: 8px; margin-top: 14px; flex-wrap: wrap; }
        .btn-tool { background: transparent; border: 1px solid #35405f; color: #6a7a9e; padding: 4px 14px; border-radius: 30px; font-size: 11px; cursor: pointer; transition: 0.2s; }
        .btn-tool:hover { background: #1f2740; color: #b0bedd; }
        
        .badge { border-radius: 20px; padding: 2px 12px; display: inline-block; font-size: 11px; margin-top: 4px; }
        .offline-badge { background: #1f2a45; color: #8dbcff; }
        .rebirth-badge { background: #1f1a0a; border: 1px solid #b8860b; color: #f5d742; }
        .auto-buy-badge { background: #0a1a1f; border: 1px solid #00bcd4; color: #80deea; }
        .auto-rebirth-badge { background: #1f1400; border: 1px solid #ff9800; color: #ffb74d; }
        .overclock-badge { background: #1f0a1a; border: 1px solid #ff44aa; color: #ff88cc; }

        .toast { position: fixed; bottom: 30px; left: 50%; transform: translateX(-50%) translateY(20px); background: rgba(30, 41, 59, 0.95); color: #fff; padding: 10px 24px; border-radius: 30px; font-size: 14px; font-weight: 600; border: 1px solid #4a6a9f; box-shadow: 0 10px 30px rgba(0,0,0,0.5); opacity: 0; transition: 0.3s; pointer-events: none; z-index: 10000; }
        .toast.show { opacity: 1; transform: translateX(-50%) translateY(0); }
        .toast.error { border-color: #ff4444; color: #ffaaaa; }
        
        .modal-mask { position: fixed; inset: 0; background: rgba(0,0,0,0.8); backdrop-filter: blur(4px); display: none; justify-content: center; align-items: center; z-index: 9999; padding: 20px; }
        .modal-mask.show { display: flex; }
        .modal-content { background: #141a2b; border: 1px solid #4a6a9f; border-radius: 32px; padding: 24px; max-width: 360px; width: 100%; text-align: center; box-shadow: 0 20px 40px rgba(0,0,0,0.8); }
        .modal-content h2 { color: #f5d742; font-size: 20px; margin-bottom: 12px; }
        .modal-content p { color: #b2bfda; font-size: 14px; line-height: 1.6; margin-bottom: 20px; }
        .modal-content button { background: #2d3657; border: none; border-radius: 30px; padding: 10px 24px; color: #f5edd8; font-size: 14px; font-weight: bold; cursor: pointer; width: 100%; }

        /* 新增：帮助面板折叠样式 */
        .help-section { margin-top: 20px; text-align: left; }
        .help-toggle { color: #6a7a9e; font-size: 12px; cursor: pointer; text-decoration: underline; text-align: center; margin-bottom: 8px; }
        .help-content { display: none; background: #0b0f1b; border: 1px solid #2a3455; border-radius: 16px; padding: 14px; font-size: 12px; color: #8d9bc0; line-height: 1.6; }
        .help-content.show { display: block; }
        .help-content b { color: #f5d742; }
        .help-content .hl { color: #ff88cc; }
    </style>
</head>
<body>
    <div class="container">
        <h1>⚡ 等级模拟器</h1>
        <div class="sub">Alpha 5.8.0 · 极限难度版</div>

        <div class="level-box" id="levelBox">
            <div class="level-number" id="levelDisplay">1</div>
            <div class="level-label" id="levelLabel">当前等级</div>
        </div>

        <div class="exp-bar-wrap"><div class="exp-bar" id="expBar" style="width: 0%;"></div></div>
        <div class="exp-text"><span id="expCurrent">0.00</span><span id="expRequired">32.00</span></div>

        <div id="overclockArea" style="display:none;">
            <div class="oc-bar-wrap"><div class="oc-bar" id="ocBar"></div></div>
            <div class="oc-text" id="ocText">超频就绪</div>
        </div>

        <button class="btn-primary" id="clickBtn">
            +<span id="clickPower">1.00</span> 经验
            <div class="click-range-info" id="clickRangeInfo">固定</div>
        </button>

        <div class="upgrade-grid" id="cardBasicRow">
            <div class="upgrade-card">
                <div class="label">⚡ 点击强化</div>
                <div class="value">+<span id="manualLevel">0</span></div>
                <div class="req">需求: <span id="manualReq" class="highlight">2</span> 级</div>
                <button class="btn-upgrade" id="manualBtn">强化</button>
            </div>
            <div class="upgrade-card">
                <div class="label">🤖 自动点击</div>
                <div class="value"><span id="autoLevel">0</span> 次/秒</div>
                <div class="req">需求: <span id="autoReq" class="highlight">3</span> 级</div>
                <button class="btn-upgrade" id="autoBtn">强化</button>
            </div>
        </div>

        <div class="upgrade-grid" id="cardRandomRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #4a6a9f;">
                <div class="label">🎲 随机涨落</div>
                <div class="value"><span id="rebirthRandomLevel">0</span></div>
                <div class="req">价格: 1 转生点</div>
                <button class="btn-upgrade" id="rebirthRandomBtn">解锁</button>
            </div>
            <div class="upgrade-card" style="border-color: #8fbc8f;">
                <div class="label">📈 上限提高</div>
                <div class="value"><span id="rebirthCapLevel">0</span></div>
                <div class="req">需求: <span id="rebirthCapReq" class="highlight">6</span> 级</div>
                <button class="btn-upgrade" id="rebirthCapBtn">购买</button>
            </div>
        </div>

        <div class="upgrade-grid" id="cardMultiplierRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #ff9800;">
                <div class="label">🌟 倍率增加</div>
                <div class="value">×<span id="multiplierLevel">1</span></div>
                <div class="req">价格: 5 转生点 · 需求: <span id="multiplierReq" class="highlight">15</span> 级</div>
                <button class="btn-upgrade" id="multiplierBtn">购买</button>
            </div>
            <div class="upgrade-card" style="border-color: #b8860b;">
                <div class="label">🔁 全自动 I</div>
                <div class="value"><span id="rebirthAutoLevel">0</span></div>
                <div class="req">价格: 1 转生点</div>
                <button class="btn-upgrade" id="rebirthAutoBtn">购买</button>
            </div>
        </div>

        <!-- 新增：2个标准差 -->
        <div class="upgrade-card" id="cardStdDev" style="border-color: #ff44aa; margin: 10px 0; display:none;">
            <div class="label">📊 2个标准差</div>
            <div class="value"><span id="stdDevStatus">未购买</span></div>
            <div class="req">价格: 75 转生点 · 前置: 随机涨落</div>
            <button class="btn-upgrade" id="stdDevBtn" style="border-color:#ff44aa;">购买</button>
        </div>

        <div class="upgrade-grid" id="cardAutoBuyRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #00bcd4;" id="cardAutoBuy">
                <div class="label">🤖 自动购买升级</div>
                <div class="value"><span id="rebirthAutoBuyLevel">0</span></div>
                <div class="req">价格: 1 转生点 · 前置: 随机涨落</div>
                <button class="btn-upgrade" id="rebirthAutoBuyBtn">解锁</button>
            </div>
            <div class="upgrade-card" style="border-color: #ff9800;" id="cardAutoRebirth">
                <div class="label">🌀 自动转生</div>
                <div class="value"><span id="autoRebirthLevel">0</span></div>
                <div class="req">价格: 3 转生点 · 前置: 自动购买</div>
                <button class="btn-upgrade" id="autoRebirthBtn">解锁</button>
                <button class="btn-upgrade" id="autoRebirthToggleBtn" style="margin-top:4px;display:none;">关闭</button>
            </div>
        </div>

        <div class="upgrade-grid" id="cardAutoIIRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #d4a017;">
                <div class="label">🔁🔁 全自动 II</div>
                <div class="value"><span id="rebirthAutoIILevel">0</span></div>
                <div class="req">价格: 4 转生点 · 前置: 全自动 I</div>
                <button class="btn-upgrade" id="rebirthAutoIIBtn">购买</button>
            </div>
            <div class="upgrade-card" style="border-color: #ff9800;" id="cardAutoIIIPlaceholder">
                <div class="label">🔁🔁🔁 全自动 III</div>
                <div class="value"><span id="rebirthAutoIIILevel">0</span></div>
                <div class="req">价格: 20 转生点 · 前置: 全自动 II</div>
                <button class="btn-upgrade" id="rebirthAutoIIIBtn">购买</button>
            </div>
        </div>

        <div class="upgrade-grid" id="cardBreakLimitRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #8fbc8f;">
                <div class="label">🌌 界限突破</div>
                <div class="value"><span id="breakLimitLevel">0</span></div>
                <div class="req">价格: 5 转生点 · 可超过30级</div>
                <button class="btn-upgrade" id="breakLimitBtn">购买</button>
            </div>
            <div class="upgrade-card" style="border-color: #ff44aa;" id="cardOverclock">
                <div class="label">⚡ 经验超频</div>
                <div class="value"><span id="overclockLevel">0</span></div>
                <div class="req">价格: 50 转生点 · 12:00冷却 / 45秒×3</div>
                <button class="btn-upgrade" id="overclockBtn">购买</button>
            </div>
        </div>

        <div class="upgrade-grid" id="cardFreeLevelRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #00bcd4;">
                <div class="label">🎁 免费的等级</div>
                <div class="value"><span id="freeLevelValue">0</span></div>
                <div class="req">价格: 5 转生点 · 初始15级</div>
                <button class="btn-upgrade" id="freeLevelBtn">购买</button>
            </div>
            <div class="upgrade-card" style="border-color: #9370db;" id="cardMoreLevel">
                <div class="label">📚 更多的等级 I</div>
                <div class="value"><span id="moreLevelLevel">0</span></div>
                <div class="req">价格: 15 转生点 · 保留30级</div>
                <button class="btn-upgrade" id="moreLevelBtn">购买</button>
            </div>
        </div>

        <div class="upgrade-grid" id="cardAllLevelRow" style="display:none;">
            <div class="upgrade-card" style="border-color: #9370db;">
                <div class="label">📚📚 全部的等级</div>
                <div class="value"><span id="allLevelLevel">0</span></div>
                <div class="req">价格: 45 转生点 · 保留45级</div>
                <button class="btn-upgrade" id="allLevelBtn">购买</button>
            </div>
            <div class="upgrade-card" style="border-color: #ff9800;">
                <div class="label">🌀 自动的转化</div>
                <div class="value"><span id="autoModeLevel">0</span></div>
                <div class="req">价格: 30 转生点 · 前置: 自动转生</div>
                <button class="btn-upgrade" id="autoModeBtn">解锁</button>
            </div>
        </div>

        <div class="upgrade-card" id="cardAutoModePanel" style="border-color: #ff9800; margin: 10px 0; display:none;">
            <div class="label">🌀 自动转生设置</div>
            <div style="display: flex; justify-content: center; gap: 6px; margin: 8px 0; flex-wrap: wrap;" id="autoModeRow">
                <button data-mode="level" class="active" style="background:#2a3455;border:1px solid #b8860b;color:#f5d742;padding:4px 12px;border-radius:20px;font-size:11px;cursor:pointer;">等级</button>
                <button data-mode="time" style="background:#1a2035;border:1px solid #2a3455;color:#7b88a8;padding:4px 12px;border-radius:20px;font-size:11px;cursor:pointer;">时间</button>
                <button data-mode="amp" style="background:#1a2035;border:1px solid #2a3455;color:#7b88a8;padding:4px 12px;border-radius:20px;font-size:11px;cursor:pointer;">倍率</button>
                <button data-mode="pp" style="background:#1a2035;border:1px solid #2a3455;color:#7b88a8;padding:4px 12px;border-radius:20px;font-size:11px;cursor:pointer;">转生点</button>
            </div>
            <div style="display: flex; justify-content: center; align-items: center; gap: 6px; margin-top: 6px;">
                <span style="color: #7b88a8; font-size: 12px;">目标:</span>
                <input type="number" id="autoGoalInput" value="30" min="1" style="background:#0b0f1b;color:#b2bfda;border:1px solid #2a3455;border-radius:20px;padding:4px 10px;font-size:12px;width:80px;text-align:center;outline:none;">
                <span id="autoGoalUnit" style="color: #7b88a8; font-size: 12px;">级</span>
            </div>
        </div>

        <div class="divider"></div>
        <div class="rebirth-section">
            <button class="btn-rebirth" id="rebirthBtn2">🌀 转生</button>
        </div>
        <div class="divider"></div>

        <div class="ach-section">
            <div class="ach-header"><span>🏆 成就</span><span class="count" id="achCount">0 / 20</span></div>
            <div class="ach-list" id="achList"></div>
        </div>

        <div class="info-grid">
            <div class="info-item">总经验<strong id="totalExp">0</strong></div>
            <div class="info-item">点击次数<strong id="clickCount">0</strong></div>
            <div class="info-item">每秒自动<strong id="autoPerSec">0.00</strong></div>
        </div>
        <div class="info-grid" style="margin-top:6px;">
            <div class="info-item">放大倍率<strong id="multiplierDisplay">1.0</strong></div>
            <div class="info-item">转生点<strong id="rebirthPointsDisplay">0</strong></div>
            <div class="info-item">经验倍率<strong id="expMultiplierDisplay">1.0</strong></div>
        </div>

        <div class="import-area" id="importArea">
            <textarea id="importTextarea" placeholder="在此粘贴存档文本..."></textarea>
            <div class="import-actions">
                <button id="importConfirmBtn">✅ 恢复存档</button>
                <button id="importCancelBtn" style="background:transparent;border:1px solid #35405f;">取消</button>
            </div>
        </div>

        <div class="toolbar">
            <span class="badge offline-badge" id="offlineStatus">📡 在线</span>
            <span class="badge rebirth-badge" id="rebirthStatus">🌀 0转</span>
            <span class="badge auto-buy-badge" id="autoBuyStatus">🤖 自动购买: 关</span>
            <span class="badge auto-rebirth-badge" id="autoRebirthStatus">🌀 自动转生: 关</span>
            <span class="badge overclock-badge" id="overclockStatus">⚡ 超频: 未解锁</span>
            <button class="btn-tool" id="exportBtn">💾 导出</button>
            <button class="btn-tool" id="importBtn">📂 导入</button>
            <button class="btn-tool" id="resetBtn">↻ 重置</button>
        </div>

        <!-- 新增：帮助面板 -->
        <div class="help-section">
            <div class="help-toggle" id="helpToggle">📖 展开游戏机制与名词解释</div>
            <div class="help-content" id="helpContent">
                <b>【升级经验】</b><br>
                前 10 级经验需求呈指数翻倍。10 级后由多项式接管，200 级后指数爆炸（2.0），400 级为 2.5，之后每 100 级难度指数 +0.01。<br><br>
                
                <b>【随机涨落】</b><br>
                购买后，你的点击收益不再是固定值，而是在 <span class="hl">[基础收益, 基础收益 × (1 + 随机上限)]</span> 之间随机波动。<br><br>
                
                <b>【界限突破】</b><br>
                未突破前，转生给固定 1 点。突破后，转生点获取变为公式：<span class="hl">1 + ∛(当前等级 - 历史总转生点 - 29)</span>。若等级不够高，转生收益可能降为 0 点（只有保底机制保护）。<br><br>
                
                <b>【2个标准差】</b><br>
                在数学中，“标准差”是用来衡量数据波动幅度的。购买此升级后，你的“随机涨落”波动范围将被暴力扩张：<br>
                - 随机下限变为原来的 <span class="hl">3 倍</span><br>
                - 随机上限变为原来的 <span class="hl">2 倍</span><br>
                这意味着你的点击伤害如同过山车，最高伤害可能翻倍，但最低伤害也比以前强了 3 倍！
            </div>
        </div>
    </div>

    <div class="toast" id="toast"></div>
    <div class="modal-mask" id="offlineModal">
        <div class="modal-content">
            <h2 id="offTitle">欢迎回来！</h2>
            <p id="offBody"></p>
            <button onclick="document.getElementById('offlineModal').classList.remove('show')">收下经验</button>
        </div>
    </div>

    <script>
        const SafeStorage = {
            data: {},
            getItem(key) { try { return localStorage.getItem(key); } catch(e) { return this.data[key] || null; } },
            setItem(key, val) { try { localStorage.setItem(key, val); } catch(e) { this.data[key] = val; } },
            removeItem(key) { try { localStorage.removeItem(key); } catch(e) { delete this.data[key]; } }
        };

        class BigNum {
            constructor(m = 0, e = 0) {
                if (m === 0 || !isFinite(m)) { this.m = 0; this.e = 0; return; }
                const absM = Math.abs(m);
                const shift = Math.floor(Math.log10(absM));
                this.m = m / Math.pow(10, shift);
                this.e = e + shift;
            }
            static from(n) { return n instanceof BigNum ? n : new BigNum(Number(n) || 0); }
            add(other) {
                other = BigNum.from(other);
                if (this.m === 0) return other;
                if (other.m === 0) return this;
                const diff = this.e - other.e;
                if (diff > 15) return this;
                if (diff < -15) return other;
                if (this.e >= other.e) return new BigNum(this.m + other.m / Math.pow(10, diff), this.e);
                return new BigNum(this.m / Math.pow(10, -diff) + other.m, other.e);
            }
            sub(other) { return this.add(BigNum.from(other).neg()); }
            neg() { return new BigNum(-this.m, this.e); }
            mul(other) {
                other = BigNum.from(other);
                if (this.m === 0 || other.m === 0) return new BigNum(0, 0);
                return new BigNum(this.m * other.m, this.e + other.e);
            }
            div(other) {
                other = BigNum.from(other);
                if (other.m === 0 || this.m === 0) return new BigNum(0, 0);
                return new BigNum(this.m / other.m, this.e - other.e);
            }
            pow(n) {
                if (this.m === 0) return new BigNum(0, 0);
                if (n instanceof BigNum) n = n.toNumber();
                const log10 = (this.e + Math.log10(Math.abs(this.m))) * n;
                const e = Math.floor(log10);
                const m = Math.pow(10, log10 - e);
                return new BigNum(m, e);
            }
            floor() { if (this.e < 15) return BigNum.from(Math.floor(this.toNumber())); return this; }
            max(other) { other = BigNum.from(other); return this.gte(other) ? this : other; }
            gte(other) { other = BigNum.from(other); return this.e !== other.e ? this.e > other.e : this.m >= other.m; }
            gt(other) { return this.gte(other) && !this.eq(other); }
            lt(other) { return !this.gte(other); }
            lte(other) { return !this.gt(other); }
            eq(other) { other = BigNum.from(other); return this.m === other.m && this.e === other.e; }
            toNumber() { return this.m * Math.pow(10, this.e); }
        }

        const D = (n) => BigNum.from(n);
        const D0 = () => new BigNum(0, 0);
        const D1 = () => new BigNum(1, 0);

        function fmt(d) {
            if (!(d instanceof BigNum)) d = BigNum.from(d);
            if (d.m === 0) return "0";
            if (d.e < 6) return d.toNumber().toFixed(2);
            return d.m.toFixed(2) + "e" + d.e;
        }

        const ACHIEVEMENTS = [
            { id: 0, name: '初来乍到', req: '达到3级', type: 'level', value: 3 },
            { id: 1, name: '有点感觉了', req: '达到6级', type: 'level', value: 6 },
            { id: 2, name: '小有所成', req: '达到15级', type: 'level', value: 15 },
            { id: 3, name: '转生门槛', req: '达到30级', type: 'level', value: 30 },
            { id: 4, name: '突破极限', req: '达到60级', type: 'level', value: 60 },
            { id: 5, name: '百级首领', req: '达到100级', type: 'level', value: 100 },
            { id: 6, name: '两百级', req: '达到200级', type: 'level', value: 200 },
            { id: 7, name: '五百级', req: '达到500级', type: 'level', value: 500 },
            { id: 8, name: '两千级', req: '达到2000级', type: 'level', value: 2000 },
            { id: 9, name: '三万级', req: '达到30000级', type: 'level', value: 30000 },
            { id: 10, name: '第一次转生', req: '转生1次', type: 'rebirth', value: 1 },
            { id: 11, name: '再次出发', req: '转生2次', type: 'rebirth', value: 2 },
            { id: 12, name: '有点上瘾', req: '转生5次', type: 'rebirth', value: 5 },
            { id: 13, name: '十四重天', req: '转生14次', type: 'rebirth', value: 14 },
            { id: 14, name: '四十一阶', req: '转生41次', type: 'rebirth', value: 41 },
            { id: 15, name: '百二十二转', req: '转生122次', type: 'rebirth', value: 122 },
            { id: 16, name: '一年之转', req: '转生365次', type: 'rebirth', value: 365 },
            { id: 17, name: '千转之志', req: '转生1094次', type: 'rebirth', value: 1094 },
            { id: 18, name: '三千转', req: '转生3281次', type: 'rebirth', value: 3281 },
            { id: 19, name: '九千转', req: '转生9842次', type: 'rebirth', value: 9842 }
        ];

        function getRequiredExp(levelD) {
            const x = levelD.add(1);
            const expPart = D(32).mul(D(2).pow(x.mul(0.5).sub(1)));
            if (x.lte(3)) return expPart;
            
            let lv = levelD.toNumber();
            let diffExp = 1.25;
            if (lv >= 200 && lv < 400) {
                diffExp = 2.0;
            } else if (lv >= 400) {
                diffExp = 2.5 + Math.floor((lv - 400) / 100) * 0.01;
            }
            const powerPart = D(50).mul(D(0).add(x.sub(2)).pow(diffExp));
            return expPart.lt(powerPart) ? expPart : powerPart;
        }
        
        function getLevelCap() { return breakLimit === 1 ? D('1e15') : D(30); }

        let level = D(1), exp = D0(), totalExp = D0(), clicks = D0();
        let manualCount = D0(), autoCount = D0();
        let rebirthCount = D0(), rebirthPoints = D0();
        let totalPointsAfterBreak = D0(); 
        let rebirthAuto = 0, rebirthAutoII = 0, rebirthAutoIII = 0;
        let rebirthRandom = 0, rebirthAutoBuy = 0;
        let stdDev = 0; // 新增：2个标准差
        let autoRebirthUnlocked = 0, autoRebirthEnabled = false;
        let breakLimit = 0, freeLevel = 0, moreLevel = 0, allLevel = 0;
        let autoModeUnlocked = 0, multiplierUnlocked = 0;
        let rebirthCap = D0(), multiplierCount = D0();
        let autoMode = 'level', autoGoal = 30;
        let autoTimeStart = Date.now(), autoAmpStart = D0(), autoPPStart = D0();
        
        let overclockUnlocked = 0, overclockState = 'cooling', overclockTime = 0;
        const OC_COOL = 720, OC_ACTIVE = 45;
        let achievements = new Array(ACHIEVEMENTS.length).fill(false);
        let lastSaveTime = Date.now(), lastAutoTick = Date.now();
        const TICK_INTERVAL = 50;

        const $ = id => document.getElementById(id);
        
        let toastTimeout;
        function showToast(msg, isError = false) {
            const t = $('toast');
            t.textContent = msg;
            t.className = 'toast show' + (isError ? ' error' : '');
            clearTimeout(toastTimeout);
            toastTimeout = setTimeout(() => t.classList.remove('show'), 2500);
        }

        function showFloatText(amount) {
            const el = document.createElement('div');
            el.className = 'float-text';
            el.textContent = '+' + fmt(amount);
            el.style.left = (Math.random() * 60 + 20) + '%';
            el.style.top = '20px';
            $('levelBox').appendChild(el);
            setTimeout(() => el.remove(), 800);
        }

        function getManualReq() { return D(2).add(manualCount.mul(2)); }
        function getAutoReq() {
            if (autoCount.eq(0)) return D(3);
            if (autoCount.eq(1)) return D(5);
            return autoCount.mul(5);
        }
        function getMultiplier() { return D(1).add(rebirthCount); }
        function getAutoMultiplier() {
            let m = D1();
            if (rebirthAuto === 1) m = m.mul(2);
            if (rebirthAutoII === 1) m = m.mul(3);
            if (rebirthAutoIII === 1) m = m.mul(4);
            return m;
        }
        function getExpMultiplier() { return multiplierUnlocked === 0 ? D1() : D(1).add(multiplierCount); }
        function getOverclockMultiplier() { return (overclockUnlocked === 1 && overclockState === 'active') ? D(3) : D1(); }
        
        function getAutoPower() { return autoCount.mul(getAutoMultiplier()).mul(getExpMultiplier()).mul(getOverclockMultiplier()); }
        
        // 计算点击范围（加入2个标准差影响）
        function getClickRange() {
            const base = D(1).add(manualCount);
            const mult = getMultiplier().mul(base).mul(getExpMultiplier()).mul(getOverclockMultiplier());
            
            if (rebirthRandom === 0) return { min: mult, max: mult, isRandom: false };
            
            let extraMin = D0();
            let extraMax = rebirthCap;
            
            if (stdDev === 1) {
                extraMin = rebirthCap.mul(2); // 下限 *3 相当于额外加 2 倍
                extraMax = rebirthCap.mul(1); // 下限变成3倍，上限变成2倍？等下，这里要看原意。
                // 原意：随机范围上限*2，下限*3。
                // 原本下限是0（不加成），上限是 rebirthCap。
                // 现在下限是 基础*3，上限是 基础*2？不对。原文：“上限*2，下限*3”
                // 那就让倍数乘在这个基础 mult 上。
                // 原版：mult * (1 + random(0 ~ rebirthCap))
                // 新版：mult * 3 (下限) 到 mult * (2 + rebirthCap*2) (上限)
                extraMin = D(2); // 因为基础是 1 倍，+2 就是 3 倍
                extraMax = D(1).add(rebirthCap.mul(2)); 
                // 这里的公式稍微调整一下，保证“下限*3，上限*2”生效
                return { 
                    min: mult.mul(D(3)), 
                    max: mult.mul(D(1).add(rebirthCap).mul(D(2))), 
                    isRandom: true 
                };
            }
            
            // 原版没有标准差的情况
            return { min: mult, max: mult.mul(D(1).add(rebirthCap)), isRandom: true };
        }

        function getClickPower() {
            const range = getClickRange();
            if (!range.isRandom) return range.min;
            
            // 如果买了2个标准差
            if (stdDev === 1) {
                // 在 下限 和 上限 之间随机
                // 因为 BigNum 随机比较麻烦，我们换算成数字随机
                // 实际上就是 3 * mult 到 (1 + rebirthCap)*2 * mult
                let rand = Math.random();
                let factor = D(3).add(D(1).add(rebirthCap).mul(D(2)).sub(D(3)).mul(rand));
                return getMultiplier().mul(D(1).add(manualCount)).mul(getExpMultiplier()).mul(getOverclockMultiplier()).mul(factor);
            }
            
            // 原版随机
            let extra = rebirthCap.mul(Math.random()).floor();
            return range.min.add(range.min.mul(extra));
        }

        function getCapReq() { return D(6).add(rebirthCap.mul(3)); }
        function getMultiplierReq() { return D(15).add(multiplierCount.mul(15)); }
        
        function getRebirthMultiplierGain() {
            if (level.lt(30)) return D0();
            if (breakLimit === 0) return level.sub(29).pow(2);
            return level.sub(29).pow(0.5);
        }
        
        function calculateRebirthPoints() {
            if (level.lt(30)) return D0();
            if (breakLimit === 0) return D1();
            
            let threshold = totalPointsAfterBreak.add(29);
            if (level.lte(threshold)) {
                return D0(); 
            }
            
            let inner = level.sub(totalPointsAfterBreak).sub(29);
            return D1().add(inner.pow(1/3));
        }
        
        function getStartLevel() {
            if (allLevel === 1) return D(45);
            if (moreLevel === 1) return D(30);
            if (freeLevel === 1) return D(15);
            return D(1);
        }

        function checkLevelUp() {
            const cap = getLevelCap();
            let guard = 0;
            while (guard < 10000) {
                guard++;
                const required = getRequiredExp(level);
                if (required.lte(0)) break;
                if (exp.gte(required) && level.lt(cap)) {
                    exp = exp.sub(required);
                    level = level.add(1);
                } else {
                    if (level.gte(cap)) exp = D0();
                    break;
                }
            }
        }

        function addExp(amount, isManual = true) {
            if (level.gte(getLevelCap())) { if (isManual) clicks = clicks.add(1); return; }
            if (amount.lt(0) || !isFinite(amount.toNumber())) return; 
            exp = exp.add(amount);
            totalExp = totalExp.add(amount);
            if (isManual) clicks = clicks.add(1);
            checkLevelUp();
            render();
        }

        let isHolding = false, holdTimer = null;
        function doClick() {
            const power = getClickPower();
            addExp(power, true);
            showFloatText(power);
        }

        $('clickBtn').addEventListener('mousedown', () => {
            isHolding = true;
            doClick();
            holdTimer = setInterval(doClick, 80);
        });
        window.addEventListener('mouseup', () => { isHolding = false; clearInterval(holdTimer); });
        window.addEventListener('keydown', (e) => {
            if ((e.key === ' ' || e.key === 'Enter') && !isHolding && document.activeElement.tagName !== 'INPUT') {
                e.preventDefault(); isHolding = true; doClick(); holdTimer = setInterval(doClick, 80);
            }
        });
        window.addEventListener('keyup', (e) => {
            if (e.key === ' ' || e.key === 'Enter') { isHolding = false; clearInterval(holdTimer); }
        });

        function shakeBtn(id) {
            const el = $(id);
            if (el) { el.classList.add('shake'); setTimeout(() => el.classList.remove('shake'), 300); }
        }

        function buyManual() { if (level.gte(getManualReq())) { manualCount = manualCount.add(1); render(); } else { shakeBtn('manualBtn'); showToast('等级不足！', true); } }
        function buyAuto() { if (level.gte(getAutoReq())) { autoCount = autoCount.add(1); render(); } else { shakeBtn('autoBtn'); showToast('等级不足！', true); } }
        function buyMultiplier() {
            if (multiplierUnlocked === 0) {
                if (rebirthPoints.gte(5)) { rebirthPoints = rebirthPoints.sub(5); multiplierUnlocked = 1; render(); }
                else { shakeBtn('multiplierBtn'); showToast('转生点不足！', true); }
            } else {
                if (level.gte(getMultiplierReq())) { multiplierCount = multiplierCount.add(1); render(); }
                else { shakeBtn('multiplierBtn'); showToast('等级不足！', true); }
            }
        }
        function buyOverclock() { if (rebirthPoints.gte(50) && overclockUnlocked === 0) { rebirthPoints = rebirthPoints.sub(50); overclockUnlocked = 1; overclockState = 'cooling'; overclockTime = 0; render(); } else { shakeBtn('overclockBtn'); showToast('转生点不足！', true); } }
        function buyRebirthAuto() { if (rebirthPoints.gte(1) && rebirthAuto === 0) { rebirthPoints = rebirthPoints.sub(1); rebirthAuto = 1; render(); } else { shakeBtn('rebirthAutoBtn'); showToast('转生点不足！', true); } }
        function buyRebirthAutoII() { if (rebirthAuto === 1 && rebirthPoints.gte(4) && rebirthAutoII === 0) { rebirthPoints = rebirthPoints.sub(4); rebirthAutoII = 1; render(); } else { shakeBtn('rebirthAutoIIBtn'); showToast('条件不足！', true); } }
        function buyRebirthAutoIII() { if (rebirthAutoII === 1 && rebirthPoints.gte(20) && rebirthAutoIII === 0) { rebirthPoints = rebirthPoints.sub(20); rebirthAutoIII = 1; render(); } else { shakeBtn('rebirthAutoIIIBtn'); showToast('条件不足！', true); } }
        function buyRebirthRandom() { if (rebirthPoints.gte(1) && rebirthRandom === 0) { rebirthPoints = rebirthPoints.sub(1); rebirthRandom = 1; render(); } else { shakeBtn('rebirthRandomBtn'); showToast('转生点不足！', true); } }
        function buyRebirthCap() { if (rebirthRandom === 1 && level.gte(getCapReq())) { rebirthCap = rebirthCap.add(1); render(); } else { shakeBtn('rebirthCapBtn'); showToast('条件不足！', true); } }
        
        function buyRebirthAutoBuy() { 
            if (rebirthAutoBuy === 1) { showToast('已解锁！'); return; }
            if (rebirthPoints.gte(1) && rebirthRandom === 1) { 
                rebirthPoints = rebirthPoints.sub(1); rebirthAutoBuy = 1; render(); showToast("✅ 已解锁自动购买！"); 
            } else { shakeBtn('rebirthAutoBuyBtn'); showToast('需1转生点且解锁随机涨落！', true); } 
        }
        
        function buyBreakLimit() { if (rebirthPoints.gte(5) && breakLimit === 0) { rebirthPoints = rebirthPoints.sub(5); breakLimit = 1; render(); } else { shakeBtn('breakLimitBtn'); showToast('转生点不足！', true); } }
        function buyFreeLevel() { if (rebirthPoints.gte(5) && freeLevel === 0) { rebirthPoints = rebirthPoints.sub(5); freeLevel = 1; render(); } else { shakeBtn('freeLevelBtn'); showToast('转生点不足！', true); } }
        function buyMoreLevel() { if (rebirthPoints.gte(15) && moreLevel === 0) { rebirthPoints = rebirthPoints.sub(15); moreLevel = 1; render(); } else { shakeBtn('moreLevelBtn'); showToast('转生点不足！', true); } }
        function buyAllLevel() { if (rebirthPoints.gte(45) && allLevel === 0 && moreLevel === 1) { rebirthPoints = rebirthPoints.sub(45); allLevel = 1; render(); } else { shakeBtn('allLevelBtn'); showToast('条件不足！', true); } }
        function buyAutoMode() { if (rebirthPoints.gte(30) && autoModeUnlocked === 0 && autoRebirthUnlocked === 1) { rebirthPoints = rebirthPoints.sub(30); autoModeUnlocked = 1; render(); } else { shakeBtn('autoModeBtn'); showToast('条件不足！', true); } }
        function unlockAutoRebirth() { if (rebirthPoints.gte(3) && autoRebirthUnlocked === 0 && rebirthAutoBuy === 1) { rebirthPoints = rebirthPoints.sub(3); autoRebirthUnlocked = 1; autoRebirthEnabled = true; render(); } else { shakeBtn('autoRebirthBtn'); showToast('条件不足！', true); } }
        function toggleAutoRebirth() { if (autoRebirthUnlocked === 1) { autoRebirthEnabled = !autoRebirthEnabled; render(); } }
        
        // 新增：购买2个标准差
        function buyStdDev() { 
            if (rebirthPoints.gte(75) && stdDev === 0 && rebirthRandom === 1) { 
                rebirthPoints = rebirthPoints.sub(75); 
                stdDev = 1; 
                render(); 
                showToast("✅ 已解锁 2个标准差！"); 
            } else { 
                shakeBtn('stdDevBtn'); 
                showToast('需75转生点且解锁随机涨落！', true); 
            } 
        }

        function performRebirth(silent = false) {
            if (level.lt(30)) {
                if (!silent) { shakeBtn('rebirthBtn2'); showToast(`当前等级 ${fmt(level)}，需要达到 30 级才能转生！`, true); }
                return;
            }
            const multiplierGain = getRebirthMultiplierGain();
            const pointsGained = calculateRebirthPoints();
            
            rebirthCount = rebirthCount.add(multiplierGain);
            rebirthPoints = rebirthPoints.add(pointsGained);
            
            if (breakLimit === 1) {
                totalPointsAfterBreak = totalPointsAfterBreak.add(pointsGained);
            }
            
            level = getStartLevel(); exp = D0(); totalExp = D0(); clicks = D0();
            manualCount = D0(); autoCount = D0(); multiplierCount = D0(); rebirthCap = D0();
            autoTimeStart = Date.now(); autoAmpStart = getMultiplier(); autoPPStart = rebirthPoints;
            
            render(); saveGame();
            if (!silent) showToast(`✅ 转生成功！倍率 +${fmt(multiplierGain)}，转生点 +${fmt(pointsGained)}`);
        }

        function render() {
            const show = (id, cond) => { const el = $(id); if(el) el.style.display = cond ? '' : 'none'; };
            show('cardRandomRow', rebirthRandom === 1 || rebirthPoints.gte(1) || rebirthCount.gte(1));
            show('cardMultiplierRow', rebirthRandom === 1);
            show('cardAutoBuyRow', rebirthRandom === 1);
            show('cardAutoRebirth', rebirthAutoBuy === 1);
            show('cardAutoIIRow', rebirthAuto === 1);
            show('cardAutoIIIPlaceholder', rebirthAutoII === 1);
            show('cardBreakLimitRow', rebirthRandom === 1);
            show('cardOverclock', breakLimit === 1);
            show('cardFreeLevelRow', breakLimit === 1);
            show('cardMoreLevel', freeLevel === 1);
            show('cardAllLevelRow', moreLevel === 1);
            show('cardAutoModePanel', autoModeUnlocked === 1);
            show('cardStdDev', rebirthRandom === 1 || stdDev === 1); // 显示2个标准差卡片
            
            const autoBuyCard = $('cardAutoBuy');
            if (autoBuyCard) autoBuyCard.style.display = rebirthAutoBuy === 0 ? '' : 'none';

            const required = getRequiredExp(level);
            const cap = getLevelCap();
            const isCapped = level.gte(cap);
            let percent = isCapped ? 100 : Math.min(100, exp.div(required).mul(100).toNumber());
            const range = getClickRange();

            $('levelDisplay').textContent = fmt(level);
            $('levelLabel').textContent = isCapped ? `当前等级 (上限∞)` : '当前等级';
            $('expBar').style.width = percent + '%';
            $('expCurrent').textContent = isCapped ? 'MAX' : fmt(exp);
            $('expRequired').textContent = isCapped ? 'MAX' : fmt(required);
            $('totalExp').textContent = fmt(totalExp);
            $('clickCount').textContent = fmt(clicks);
            $('clickPower').textContent = fmt(range.isRandom ? range.max : range.min);
            $('autoPerSec').textContent = fmt(getAutoPower());
            $('clickRangeInfo').textContent = range.isRandom ? `🎲 ${fmt(range.min)} ~ ${fmt(range.max)}` : `固定 ${fmt(range.min)}`;

            const updateBtn = (id, isUnlocked, textLock, textBuy) => {
                const btn = $(id);
                if (isUnlocked) { btn.textContent = textBuy; btn.classList.remove('disabled'); }
                else { btn.textContent = textLock; btn.classList.add('disabled'); }
            };

            $('manualLevel').textContent = fmt(manualCount); $('manualReq').textContent = fmt(getManualReq());
            updateBtn('manualBtn', level.gte(getManualReq()), '🔒 需升级', '强化');
            $('autoLevel').textContent = fmt(autoCount); $('autoReq').textContent = fmt(getAutoReq());
            updateBtn('autoBtn', level.gte(getAutoReq()), '🔒 需升级', '强化');

            $('multiplierLevel').textContent = fmt(getExpMultiplier()); $('multiplierReq').textContent = fmt(getMultiplierReq());
            if (multiplierUnlocked === 0) updateBtn('multiplierBtn', rebirthPoints.gte(5), '🔒 需5点', '解锁');
            else updateBtn('multiplierBtn', level.gte(getMultiplierReq()), '🔒 需升级', '购买');

            $('overclockLevel').textContent = overclockUnlocked;
            updateBtn('overclockBtn', rebirthPoints.gte(50) || overclockUnlocked === 1, '🔒 需50点', overclockUnlocked===1?'✅ 已购':'购买');

            $('rebirthAutoLevel').textContent = rebirthAuto;
            updateBtn('rebirthAutoBtn', rebirthPoints.gte(1) || rebirthAuto===1, '🔒 需1点', rebirthAuto===1?'✅ 已购':'购买');

            $('rebirthAutoIILevel').textContent = rebirthAutoII;
            updateBtn('rebirthAutoIIBtn', rebirthAuto===1 && rebirthPoints.gte(4), '🔒 需前置', '购买');

            $('rebirthAutoIIILevel').textContent = rebirthAutoIII;
            updateBtn('rebirthAutoIIIBtn', rebirthAutoII===1 && rebirthPoints.gte(20), '🔒 需前置', '购买');

            $('rebirthRandomLevel').textContent = rebirthRandom;
            updateBtn('rebirthRandomBtn', rebirthPoints.gte(1) || rebirthRandom===1, '🔒 需1点', rebirthRandom===1?'✅ 已解锁':'解锁');

            $('rebirthCapLevel').textContent = fmt(rebirthCap); $('rebirthCapReq').textContent = fmt(getCapReq());
            updateBtn('rebirthCapBtn', rebirthRandom===1 && level.gte(getCapReq()), '🔒 需升级', '购买');

            $('rebirthAutoBuyLevel').textContent = rebirthAutoBuy;
            if (rebirthAutoBuy === 1) updateBtn('rebirthAutoBuyBtn', false, '', '✅ 已解锁');
            else updateBtn('rebirthAutoBuyBtn', rebirthPoints.gte(1) && rebirthRandom===1, '🔒 需前置', '解锁');

            $('breakLimitLevel').textContent = breakLimit;
            updateBtn('breakLimitBtn', rebirthPoints.gte(5) || breakLimit===1, '🔒 需5点', breakLimit===1?'✅ 已购':'购买');

            $('freeLevelValue').textContent = freeLevel;
            updateBtn('freeLevelBtn', rebirthPoints.gte(5) || freeLevel===1, '🔒 需5点', freeLevel===1?'✅ 已购':'购买');

            $('moreLevelLevel').textContent = moreLevel;
            updateBtn('moreLevelBtn', rebirthPoints.gte(15) || moreLevel===1, '🔒 需15点', moreLevel===1?'✅ 已购':'购买');

            $('allLevelLevel').textContent = allLevel;
            updateBtn('allLevelBtn', moreLevel===1 && rebirthPoints.gte(45), '🔒 需前置', '购买');

            $('autoModeLevel').textContent = autoModeUnlocked;
            updateBtn('autoModeBtn', autoRebirthUnlocked===1 && rebirthPoints.gte(30), '🔒 需前置', '解锁');

            $('autoRebirthLevel').textContent = autoRebirthUnlocked;
            if (autoRebirthUnlocked === 1) {
                updateBtn('autoRebirthBtn', false, '', '✅ 已解锁');
                $('autoRebirthToggleBtn').style.display = 'block';
                $('autoRebirthToggleBtn').textContent = autoRebirthEnabled ? '关闭自动转生' : '开启自动转生';
                $('autoRebirthToggleBtn').classList.remove('disabled');
            } else {
                updateBtn('autoRebirthBtn', rebirthAutoBuy===1 && rebirthPoints.gte(3), '🔒 需前置', '解锁');
                $('autoRebirthToggleBtn').style.display = 'none';
            }

            // 更新 2个标准差 卡片
            $('stdDevStatus').textContent = stdDev === 1 ? '已激活' : '未购买';
            if (stdDev === 1) updateBtn('stdDevBtn', false, '', '✅ 已激活');
            else updateBtn('stdDevBtn', rebirthPoints.gte(75) && rebirthRandom === 1, '🔒 需75点', '购买');

            document.querySelectorAll('#autoModeRow button').forEach(btn => {
                const isActive = btn.dataset.mode === autoMode;
                btn.style.background = isActive ? '#2a3455' : '#1a2035';
                btn.style.borderColor = isActive ? '#b8860b' : '#2a3455';
                btn.style.color = isActive ? '#f5d742' : '#7b88a8';
            });
            $('autoGoalUnit').textContent = autoMode==='level'?'级':autoMode==='time'?'秒':autoMode==='amp'?'倍':'点';

            const canRebirth = level.gte(30);
            const btnReb = $('rebirthBtn2');
            btnReb.textContent = canRebirth ? '🌀 转生' : '🔒 需要 30 级';
            if (canRebirth) btnReb.classList.remove('disabled');
            else btnReb.classList.add('disabled');

            if (breakLimit === 1) {
                $('rebirthPointsDisplay').textContent = fmt(rebirthPoints) + " (累计:" + fmt(totalPointsAfterBreak) + ")";
            } else {
                $('rebirthPointsDisplay').textContent = fmt(rebirthPoints);
            }
            $('multiplierDisplay').textContent = fmt(getMultiplier());
            $('expMultiplierDisplay').textContent = fmt(getExpMultiplier());
            $('rebirthStatus').textContent = `🌀 ${fmt(rebirthCount)}转`;
            $('autoBuyStatus').textContent = rebirthAutoBuy === 1 ? '🤖 自动购买: 开' : '🤖 自动购买: 关';
            $('autoRebirthStatus').textContent = autoRebirthEnabled ? '🌀 自动转生: 开' : '🌀 自动转生: 关';
            $('overclockStatus').textContent = overclockUnlocked === 1 ? (overclockState === 'active' ? '⚡ 超频: 激活中' : '⚡ 超频: 冷却中') : '⚡ 超频: 未解锁';

            const diff = Math.floor((Date.now() - lastSaveTime) / 1000);
            $('offlineStatus').textContent = diff < 60 ? '📡 在线' : `📡 离线: ${Math.floor(diff/60)}m`;

            if (overclockUnlocked === 1) {
                $('overclockArea').style.display = 'block';
                if (overclockState === 'active') {
                    const remain = OC_ACTIVE - overclockTime;
                    $('ocBar').style.width = (overclockTime / OC_ACTIVE * 100) + '%';
                    $('ocBar').style.background = 'linear-gradient(90deg, #ff44aa, #ff88cc)';
                    $('ocText').textContent = `⚡ 超频中！剩余 ${remain.toFixed(1)}s（×3经验）`;
                } else {
                    const remain = OC_COOL - overclockTime;
                    $('ocBar').style.width = (overclockTime / OC_COOL * 100) + '%';
                    $('ocBar').style.background = 'linear-gradient(90deg, #4a6a9f, #8db4ff)';
                    $('ocText').textContent = `冷却中... 剩余 ${remain.toFixed(0)}s`;
                }
            } else {
                $('overclockArea').style.display = 'none';
            }

            checkAchievements();
        }

        function checkAchievements() {
            let changed = false;
            ACHIEVEMENTS.forEach(ach => {
                if (achievements[ach.id]) return;
                if (ach.type === 'level' && level.gte(ach.value)) { achievements[ach.id] = true; changed = true; }
                if (ach.type === 'rebirth' && rebirthCount.gte(ach.value)) { achievements[ach.id] = true; changed = true; }
            });
            if (changed) renderAchievements();
        }
        function renderAchievements() {
            let html = '', count = 0;
            html += '<div class="ach-category" style="color:#6a7a9e;font-size:11px;margin:8px 0 4px;padding-left:4px;">📊 等级成就</div>';
            ACHIEVEMENTS.filter(a=>a.type==='level').forEach(ach => {
                const un = achievements[ach.id]; if(un) count++;
                html += `<div class="ach-item ${un?'unlocked':''}"><span class="name">${un?'✅':'🔒'} ${ach.name}</span><span class="req">${ach.req}</span></div>`;
            });
            html += '<div class="ach-category" style="color:#6a7a9e;font-size:11px;margin:8px 0 4px;padding-left:4px;">🌀 转生成就</div>';
            ACHIEVEMENTS.filter(a=>a.type==='rebirth').forEach(ach => {
                const un = achievements[ach.id]; if(un) count++;
                html += `<div class="ach-item ${un?'unlocked':''}"><span class="name">${un?'✅':'🔒'} ${ach.name}</span><span class="req">${ach.req}</span></div>`;
            });
            $('achList').innerHTML = html;
            $('achCount').textContent = `${count} / ${ACHIEVEMENTS.length}`;
        }

        function autoBuyUpgrades() {
            if (rebirthAutoBuy === 0) return;
            let bought = true; let attempt = 0;
            while (bought && attempt < 100) {
                bought = false; attempt++;
                if (level.gte(getManualReq())) { manualCount = manualCount.add(1); bought = true; }
                if (level.gte(getAutoReq())) { autoCount = autoCount.add(1); bought = true; }
                if (rebirthRandom === 1 && level.gte(getCapReq())) { rebirthCap = rebirthCap.add(1); bought = true; }
                if (multiplierUnlocked === 1 && level.gte(getMultiplierReq())) { multiplierCount = multiplierCount.add(1); bought = true; }
            }
        }
        function checkAutoRebirth() {
            if (autoRebirthUnlocked !== 1 || !autoRebirthEnabled || level.lt(30)) return;
            let should = false;
            if (autoMode === 'level' && level.gte(autoGoal)) should = true;
            if (autoMode === 'time' && (Date.now()-autoTimeStart)/1000 >= autoGoal) should = true;
            if (autoMode === 'amp' && getMultiplier().sub(autoAmpStart).gte(autoGoal)) should = true;
            if (autoMode === 'pp' && rebirthPoints.sub(autoPPStart).gte(autoGoal)) should = true;
            if (autoModeUnlocked === 0 && autoMode !== 'level') should = false;
            if (should) performRebirth(true);
        }

        function getSaveData() {
            return {
                v: '580', level: level.m+','+level.e, exp: exp.m+','+exp.e, totalExp: totalExp.m+','+totalExp.e, clicks: clicks.m+','+clicks.e,
                manualCount: manualCount.m+','+manualCount.e, autoCount: autoCount.m+','+autoCount.e,
                rebirthCount: rebirthCount.m+','+rebirthCount.e, rebirthPoints: rebirthPoints.m+','+rebirthPoints.e,
                totalPointsAfterBreak: totalPointsAfterBreak.m+','+totalPointsAfterBreak.e,
                rebirthCap: rebirthCap.m+','+rebirthCap.e, multiplierCount: multiplierCount.m+','+multiplierCount.e,
                rebirthAuto, rebirthAutoII, rebirthAutoIII, rebirthRandom, rebirthAutoBuy, stdDev,
                autoRebirthUnlocked, autoRebirthEnabled, multiplierUnlocked, breakLimit, freeLevel,
                moreLevel, allLevel, autoModeUnlocked, autoMode, autoGoal,
                overclockUnlocked, overclockState, overclockTime,
                achievements, timestamp: Date.now()
            };
        }
        
        function parseBN(str) {
            if (!str) return D0();
            if (typeof str !== 'string') return D(Number(str)||0);
            const p = str.split(',');
            if (p.length === 2) return new BigNum(Number(p[0]), Number(p[1]));
            return D(Number(str)||0);
        }

        function loadSaveData(data) {
            level = parseBN(data.level); exp = parseBN(data.exp); totalExp = parseBN(data.totalExp); clicks = parseBN(data.clicks);
            manualCount = parseBN(data.manualCount); autoCount = parseBN(data.autoCount);
            rebirthCount = parseBN(data.rebirthCount); rebirthPoints = parseBN(data.rebirthPoints);
            totalPointsAfterBreak = parseBN(data.totalPointsAfterBreak);
            rebirthCap = parseBN(data.rebirthCap); multiplierCount = parseBN(data.multiplierCount);
            rebirthAuto = data.rebirthAuto||0; rebirthAutoII = data.rebirthAutoII||0; rebirthAutoIII = data.rebirthAutoIII||0;
            rebirthRandom = data.rebirthRandom||0; rebirthAutoBuy = data.rebirthAutoBuy||0;
            stdDev = data.stdDev||0;
            autoRebirthUnlocked = data.autoRebirthUnlocked||0; autoRebirthEnabled = data.autoRebirthEnabled||false;
            multiplierUnlocked = data.multiplierUnlocked||0; breakLimit = data.breakLimit||0;
            freeLevel = data.freeLevel||0; moreLevel = data.moreLevel||0; allLevel = data.allLevel||0;
            autoModeUnlocked = data.autoModeUnlocked||0; autoMode = data.autoMode||'level'; autoGoal = data.autoGoal||30;
            overclockUnlocked = data.overclockUnlocked||0; overclockState = data.overclockState||'cooling'; overclockTime = data.overclockTime||0;
            
            if (data.achievements && data.achievements.length === ACHIEVEMENTS.length) achievements = data.achievements;
            else achievements = new Array(ACHIEVEMENTS.length).fill(false);
            
            $('autoGoalInput').value = autoGoal;
            autoTimeStart = Date.now(); autoAmpStart = getMultiplier(); autoPPStart = rebirthPoints;
            
            if (data.timestamp) {
                const seconds = (Date.now() - data.timestamp) / 1000;
                if (seconds > 60) {
                    const auto = getAutoPower();
                    if (auto.gt(0)) {
                        let totalGain = D0();
                        let rem = Math.min(seconds, 48*3600);
                        let h = 0;
                        while (rem > 0) {
                            const hs = Math.min(rem, 3600);
                            const eff = h===0 ? 0.8 : Math.max(0.1, 0.8 - 0.02*h);
                            totalGain = totalGain.add(auto.mul(hs).mul(eff));
                            rem -= hs; h++;
                        }
                        exp = exp.add(totalGain); totalExp = totalExp.add(totalGain); checkLevelUp();
                        $('offTitle').textContent = '⏰ 离线收益';
                        $('offBody').innerHTML = `离开了 <b>${(Math.min(seconds, 48*3600)/3600).toFixed(1)} 小时</b><br>获得了 <b style="color:#f5d742;font-size:18px">${fmt(totalGain)}</b> 经验`;
                        $('offlineModal').classList.add('show');
                    }
                }
            }
            render(); renderAchievements();
        }

        function saveGame() {
            SafeStorage.setItem('expSim_v580', JSON.stringify(getSaveData()));
            lastSaveTime = Date.now();
        }
        function loadGame() {
            const raw = SafeStorage.getItem('expSim_v580') || SafeStorage.getItem('expSim_v573');
            if (!raw) return false;
            try { loadSaveData(JSON.parse(raw)); return true; } catch (e) { return false; }
        }

        $('manualBtn').addEventListener('click', buyManual);
        $('autoBtn').addEventListener('click', buyAuto);
        $('multiplierBtn').addEventListener('click', buyMultiplier);
        $('overclockBtn').addEventListener('click', buyOverclock);
        $('rebirthAutoBtn').addEventListener('click', buyRebirthAuto);
        $('rebirthAutoIIBtn').addEventListener('click', buyRebirthAutoII);
        $('rebirthAutoIIIBtn').addEventListener('click', buyRebirthAutoIII);
        $('rebirthRandomBtn').addEventListener('click', buyRebirthRandom);
        $('rebirthCapBtn').addEventListener('click', buyRebirthCap);
        $('rebirthAutoBuyBtn').addEventListener('click', buyRebirthAutoBuy);
        $('stdDevBtn').addEventListener('click', buyStdDev); // 绑定按钮
        $('breakLimitBtn').addEventListener('click', buyBreakLimit);
        $('freeLevelBtn').addEventListener('click', buyFreeLevel);
        $('moreLevelBtn').addEventListener('click', buyMoreLevel);
        $('allLevelBtn').addEventListener('click', buyAllLevel);
        $('autoModeBtn').addEventListener('click', buyAutoMode);
        $('autoRebirthBtn').addEventListener('click', unlockAutoRebirth);
        $('autoRebirthToggleBtn').addEventListener('click', toggleAutoRebirth);
        $('rebirthBtn2').addEventListener('click', () => performRebirth(false));
        
        // 帮助面板开关
        $('helpToggle').addEventListener('click', () => {
            $('helpContent').classList.toggle('show');
        });

        $('autoModeRow').addEventListener('click', function(e) {
            const btn = e.target.closest('button'); if (!btn) return;
            const mode = btn.dataset.mode;
            if (autoModeUnlocked === 0 && mode !== 'level') return showToast('未解锁自动模式', true);
            autoMode = mode; render();
        });
        $('autoGoalInput').addEventListener('input', function() {
            const val = parseFloat(this.value); if (!isNaN(val) && val > 0) autoGoal = val;
        });

        $('exportBtn').addEventListener('click', () => {
            const str = btoa(encodeURIComponent(JSON.stringify(getSaveData())));
            $('importTextarea').value = str;
            $('importArea').classList.add('active');
            $('importTextarea').select();
            try { document.execCommand('copy'); showToast('✅ 存档已复制到剪贴板！'); } 
            catch(e) { showToast('请手动复制文本框内容', true); }
        });
        $('importBtn').addEventListener('click', () => {
            $('importArea').classList.toggle('active');
            if ($('importArea').classList.contains('active')) { $('importTextarea').value = ''; $('importTextarea').focus(); }
        });
        $('importCancelBtn').addEventListener('click', () => $('importArea').classList.remove('active'));
        $('importConfirmBtn').addEventListener('click', () => {
            const text = $('importTextarea').value.trim();
            if (!text) return showToast('请输入存档内容', true);
            try {
                const data = JSON.parse(decodeURIComponent(atob(text)));
                loadSaveData(data); saveGame();
                $('importArea').classList.remove('active');
                showToast('✅ 导入成功！');
            } catch (e) { showToast('❌ 存档无效或损坏', true); }
        });
        
        let resetConfirm = false;
        $('resetBtn').addEventListener('click', function() {
            if (!resetConfirm) {
                this.textContent = '⚠️ 再点一次确认清空！';
                this.style.backgroundColor = '#ff4444';
                this.style.color = '#fff';
                resetConfirm = true;
                setTimeout(() => {
                    if (resetConfirm) {
                        this.textContent = '↻ 重置';
                        this.style.backgroundColor = '';
                        this.style.color = '';
                        resetConfirm = false;
                    }
                }, 3000);
            } else {
                SafeStorage.removeItem('expSim_v580');
                SafeStorage.removeItem('expSim_v573');
                location.reload();
            }
        });

        function frameLoop() {
            const now = Date.now();
            const elapsed = now - lastAutoTick;
            if (elapsed >= TICK_INTERVAL) {
                const ticks = Math.floor(elapsed / TICK_INTERVAL);
                const autoPower = getAutoPower();
                if (autoPower.gt(0) && level.lt(getLevelCap())) {
                    const gain = autoPower.div(20).mul(ticks);
                    exp = exp.add(gain); totalExp = totalExp.add(gain);
                    checkLevelUp();
                }
                lastAutoTick += ticks * TICK_INTERVAL;
                
                autoBuyUpgrades();
                checkAutoRebirth();
                
                if (overclockUnlocked === 1) {
                    overclockTime += (elapsed / 1000);
                    if (overclockState === 'cooling' && overclockTime >= OC_COOL) { overclockTime = 0; overclockState = 'active'; }
                    else if (overclockState === 'active' && overclockTime >= OC_ACTIVE) { overclockTime = 0; overclockState = 'cooling'; }
                }
                render();
            }
            requestAnimationFrame(frameLoop);
        }

        const loaded = loadGame();
        if (!loaded) { render(); renderAchievements(); }
        requestAnimationFrame(frameLoop);
        setInterval(saveGame, 3000);
        window.addEventListener('beforeunload', saveGame);
    </script>
</body>
</html>

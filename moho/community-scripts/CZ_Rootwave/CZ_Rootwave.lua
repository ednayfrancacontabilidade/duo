-- **************************************************
-- Script: CZ_Rootwave
-- Version: 2.5
-- Description: Natural soft wave with physical inertia, supports start/end time. (Sóng mềm tự nhiên có quán tính vật lý, hỗ trợ thời gian bắt đầu / kết thúc.)
-- Author: Cong (2025)
-- License: Free for personal and educational use
-- Last updated: 2026-01-17
-- **************************************************

--[[
    ✅ Root Bone Naming Syntax / Cú pháp đặt tên xương Root:
        RootWave(amp, speed)
        RootWave(amp, speed, startFrame, endFrame)

    👉 Example / Ví dụ: RootWave(0.4, 0.07, 10, 120)
--]]

if (waveData == nil) then waveData = {} end

function LayerScript(moho)
    local skel = moho:Skeleton()
    if skel == nil then return end

    local layerID = tostring(moho.layer)
    if waveData[layerID] == nil then waveData[layerID] = {} end

    local root = skel:Bone(0)
    if root == nil then return end
    local rootName = root:Name() or ""
    if not string.find(rootName, "Wave") then return end

    -- 🔸 Extract parameters from name / Lấy tham số trong ngoặc
    local params = {}
    for num in string.gmatch(rootName, "[-%d%.]+") do
        table.insert(params, tonumber(num))
    end

    local amp    = params[1] or 0.4
    local speed  = params[2] or 0.07
    local startF = params[3] or 0
    local endF   = params[4] or -1

    local frame = moho.frame or 0
    local dt = 1
    local active = (frame >= startF and (endF < 0 or frame <= endF))

    -- 🌬️ Natural drift / Gió tự nhiên
    if waveData[layerID].drift == nil then waveData[layerID].drift = math.random() * 10 end
    local w = waveData[layerID]
    w.drift = w.drift + 0.002
    local wind = math.sin(w.drift * 0.4) * math.pi * 0.25
    local t = frame * speed + wind

    -- 🌙 Physical Ease-in/out
    local easeFactor = 1.0
    if endF > 0 then
        local dur = endF - startF
        if dur > 0 then
            local progress = (frame - startF) / dur
            progress = math.max(0, math.min(1, progress))
            if progress < 0.3 then
                easeFactor = progress / 0.3
            elseif progress > 0.7 then
                easeFactor = (1 - progress) / 0.3
            else
                easeFactor = 1
            end
        end
    else
        easeFactor = math.min(frame / 20, 1)
    end

    -- 🧠 Individual bone inertia / Quán tính riêng cho từng xương
    for i = 0, skel:CountBones()-1 do
        local bone = skel:Bone(i)
        if bone ~= nil then
            local key = layerID .. "_bone" .. i
            if w[key] == nil then
                w[key] = {phase = 0, velocity = 0, angle = 0}
            end
            local d = w[key]

            -- Target wave / Tạo sóng mục tiêu
            local delay = i * 0.25
            local targetAngle = math.sin(t - delay) * amp * (0.95 ^ i) * easeFactor

            -- Physical acceleration / Gia tốc vật lý
            local stiffness = 0.15      -- Response softness / độ "mềm"
            local damping   = 0.85      -- Friction / ma sát
            d.velocity = d.velocity + (targetAngle - d.angle) * stiffness
            if not active then d.velocity = d.velocity * damping end

            -- Update rotation with inertia / Cập nhật xoay có quán tính
            d.angle = d.angle + d.velocity * dt
            bone.fAngle = d.angle
        end
    end

    skel:UpdateBoneMatrix()
end
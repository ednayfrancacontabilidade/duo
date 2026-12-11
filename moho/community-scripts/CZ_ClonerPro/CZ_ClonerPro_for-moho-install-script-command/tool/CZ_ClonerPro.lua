-- **************************************************
-- Script:      CZ_ClonerPro
-- Version:     1.4
-- Author:      congz
-- Description: Clone/duplicate selected layer(s) into multiple copies.
--              14 modes: Grid, Linear Row, Circular, Random Scatter,
--              3D Scatter, Text Shape, Spiral, Heart, Star, Wave,
--              Arc / Fan, Frame / Border, Honeycomb, 3D Tunnel.
--              Multi-source cloning, anti-overlap scatter, Z-depth sort.
-- Type:        Button/Menu Script
-- **************************************************

ScriptName = "CZ_ClonerPro"

CZ_ClonerPro = CZ_ClonerPro or {}

local NUM_MODES = 14

-- Default persistent settings
local function MakeDefaultCfg()
	return {
		mode         = 6,     -- 1=Grid..10=Wave, 11=Arc/Fan, 12=Frame/Border, 13=Honeycomb, 14=3D Tunnel
		count        = 10,
		cols         = 5,
		spacingX     = 1.5,
		spacingY     = 1.5,
		linearAngle  = 0.0,
		linearLines  = 1,
		radius       = 3.0,
		circStart    = 0.0,
		circRings    = 1,
		rangeX       = 5.0,
		rangeY       = 5.0,
		rangeZ       = 3.0,
		text         = "MOHO",
		charScale    = 0.5,
		textStroke   = 1,
		textGap      = 1.0,
		spiralTurns  = 2.0,
		spiralOuter  = 4.0,
		spiralInner  = 0.3,
		heartSize    = 3.0,
		heartStroke  = 1,
		heartAngle   = 0.0,
		starSize     = 3.0,
		starPoints   = 5,
		starInner    = 0.45,
		waveLen      = 8.0,
		waveAmp      = 1.5,
		waveCycles   = 2.0,
		arcRadius    = 3.0,
		arcAngle     = 180.0,
		arcStart     = 0.0,
		frameW       = 6.0,
		frameH       = 4.0,
		frameStroke  = 1,
		hexCols      = 5,
		hexSpaceX    = 1.5,
		hexSpaceY    = 1.3,
		tunnelZ      = 1.0,
		tunnelTwist  = 15.0,
		tunnelSpread = 0.0,
		scaleMin     = 1.0,
		scaleMax     = 1.0,
		rotMin       = 0.0,
		rotMax       = 0.0,
		opacMin      = 1.0,
		opacMax      = 1.0,
	}
end

local function FmtNum(v, isInt)
	if v == nil then return "" end
	if isInt then return tostring(math.floor(v + 0.5)) end
	local s = string.format("%.2f", v)
	s = s:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
	if s == "-0" then s = "0" end
	return s
end

-- Rounded numeric helper for TextControl:SetValue()
local function CleanNum(v, isInt)
	if v == nil then return 0 end
	if isInt then return math.floor(v + 0.5) end
	return tonumber(FmtNum(v, false)) or v
end

do
	if not CZ_ClonerPro.cfg then
		CZ_ClonerPro.cfg = MakeDefaultCfg()
	else
		local defs = MakeDefaultCfg()
		for k, v in pairs(defs) do
			if CZ_ClonerPro.cfg[k] == nil then CZ_ClonerPro.cfg[k] = v end
		end
		if CZ_ClonerPro.cfg.charScale <= 0 then CZ_ClonerPro.cfg.charScale = 0.5 end
	end
end

-- ============================================================
-- Script Info
-- ============================================================

function CZ_ClonerPro:Name()
	return "CZ Cloner Pro"
end

function CZ_ClonerPro:Version()
	return "1.4"
end

function CZ_ClonerPro:Description()
	return "Clone selected layer(s) into 14 layouts: Grid, Linear, Circular, Scatter, 3D Scatter, Text, Spiral, Heart, Star, Wave, Arc, Frame, Honeycomb, 3D Tunnel."
end

function CZ_ClonerPro:Creator()
	return "congz"
end

function CZ_ClonerPro:UILabel()
	return "CZ Cloner Pro"
end

-- ============================================================
-- Relevance / Enable checks
-- ============================================================

function CZ_ClonerPro:IsRelevant(moho)
	return (moho.document ~= nil)
end

function CZ_ClonerPro:IsEnabled(moho)
	if moho.document == nil then return false end
	if moho.layer == nil then return false end
	return true
end

-- ============================================================
-- Random helper
-- ============================================================

local function RandomFloat(min, max)
	return min + math.random() * (max - min)
end

-- ============================================================
-- Arrangement: Grid
-- ============================================================

local function ArrangeGrid(count, cols, spacingX, spacingY)
	local positions = {}
	local rows = math.ceil(count / cols)
	local totalW = (cols - 1) * spacingX
	local totalH = (rows - 1) * spacingY
	local startX = -totalW / 2
	local startY = totalH / 2

	local idx = 0
	for r = 0, rows - 1 do
		for c = 0, cols - 1 do
			idx = idx + 1
			if idx > count then break end
			table.insert(positions, {
				x = startX + c * spacingX,
				y = startY - r * spacingY
			})
		end
		if idx > count then break end
	end
	return positions
end

-- ============================================================
-- Arrangement: Linear Row (Stroke = 1 or 2 parallel rows)
-- ============================================================

local function ArrangeLinear(count, spacing, angle, strokeCount)
	local positions = {}
	local strokes = math.max(1, math.min(2, math.floor((strokeCount or 1) + 0.5)))

	local radAngle = math.rad(angle)
	local dx, dy = math.cos(radAngle), math.sin(radAngle)
	local px, py = math.sin(radAngle), -math.cos(radAngle)

	for r = 0, strokes - 1 do
		local rowOff = (r - (strokes - 1) / 2) * spacing
		for i = 0, count - 1 do
			local colOff = (i - (count - 1) / 2) * spacing
			table.insert(positions, {
				x = colOff * dx + rowOff * px,
				y = colOff * dy + rowOff * py,
				z = 0
			})
		end
	end
	return positions
end

-- ============================================================
-- Arrangement: Circular (Stroke = 1 or 2 concentric rings)
-- ============================================================

local function ArrangeCircular(count, radius, startAngle, strokeCount)
	local positions = {}
	local rings = math.max(1, math.min(2, math.floor((strokeCount or 1) + 0.5)))
	local startRad = math.rad(startAngle)

	if rings == 1 then
		local angleStep = (2 * math.pi) / count
		for i = 0, count - 1 do
			local angle = startRad + i * angleStep
			table.insert(positions, {
				x = radius * math.cos(angle),
				y = radius * math.sin(angle),
				z = 0
			})
		end
		return positions
	end

	-- Thicken circle into 'rings' concentric layers centered on 'radius' with matched spacing
	local arcStep = (2 * math.pi * radius) / math.max(1, count)
	local maxDr = (radius * 0.85) / math.max(1, (rings - 1) / 2)
	local dr = math.min(arcStep, maxDr)

	for rk = 0, rings - 1 do
		local r = radius + (rk - (rings - 1) / 2) * dr
		if r < 0.05 then r = 0.05 end
		local n = math.max(3, math.floor((2 * math.pi * r) / arcStep + 0.5))
		local step = (2 * math.pi) / n
		for i = 0, n - 1 do
			local angle = startRad + i * step
			table.insert(positions, {
				x = r * math.cos(angle),
				y = r * math.sin(angle),
				z = 0
			})
		end
	end
	return positions
end

-- ============================================================
-- Arrangement: Random Scatter (2D anti-overlap via best-candidate)
-- ============================================================

local function ArrangeRandom(count, rangeX, rangeY)
	local positions = {}
	local area = math.max(1e-4, (2 * rangeX) * (2 * rangeY))
	local minDist = 0.65 * math.sqrt(area / math.max(1, count))
	local minDistSq = minDist * minDist
	local maxAttempts = 24

	for i = 1, count do
		local bestX, bestY, bestDistSq = 0, 0, -1
		local attempts = (i == 1) and 1 or maxAttempts

		for _ = 1, attempts do
			local cx = RandomFloat(-rangeX, rangeX)
			local cy = RandomFloat(-rangeY, rangeY)

			local nearestSq = math.huge
			for j = 1, #positions do
				local dx = cx - positions[j].x
				local dy = cy - positions[j].y
				local dSq = dx * dx + dy * dy
				if dSq < nearestSq then
					nearestSq = dSq
					if nearestSq <= bestDistSq then break end
				end
			end

			if nearestSq >= minDistSq then
				bestX, bestY = cx, cy
				break
			elseif nearestSq > bestDistSq then
				bestDistSq = nearestSq
				bestX, bestY = cx, cy
			end
		end

		table.insert(positions, {
			x = bestX,
			y = bestY,
			z = 0
		})
	end
	return positions
end

-- ============================================================
-- Arrangement: 3D Scatter (X, Y, Z anti-overlap + front-to-back Z sort)
-- ============================================================

local function ArrangeRandom3D(count, rangeX, rangeY, rangeZ)
	local positions = {}
	local vol = math.max(1e-4, (2 * rangeX) * (2 * rangeY) * (2 * rangeZ))
	local minDist = 0.65 * (vol / math.max(1, count)) ^ (1 / 3)
	local minDistSq = minDist * minDist
	local maxAttempts = 24

	for i = 1, count do
		local bestX, bestY, bestZ, bestDistSq = 0, 0, 0, -1
		local attempts = (i == 1) and 1 or maxAttempts

		for _ = 1, attempts do
			local cx = RandomFloat(-rangeX, rangeX)
			local cy = RandomFloat(-rangeY, rangeY)
			local cz = RandomFloat(-rangeZ, rangeZ)

			local nearestSq = math.huge
			for j = 1, #positions do
				local dx = cx - positions[j].x
				local dy = cy - positions[j].y
				local dz = cz - positions[j].z
				local dSq = dx * dx + dy * dy + dz * dz
				if dSq < nearestSq then
					nearestSq = dSq
					if nearestSq <= bestDistSq then break end
				end
			end

			if nearestSq >= minDistSq then
				bestX, bestY, bestZ = cx, cy, cz
				break
			elseif nearestSq > bestDistSq then
				bestDistSq = nearestSq
				bestX, bestY, bestZ = cx, cy, cz
			end
		end

		table.insert(positions, {
			x = bestX,
			y = bestY,
			z = bestZ
		})
	end

	-- Sort descending by Z (+Z is closer to Moho camera -> placed at top of group stack)
	table.sort(positions, function(a, b)
		return (a.z or 0) > (b.z or 0)
	end)

	return positions
end

-- ============================================================
-- Polyline Uniform Arc-Length Resampler (for Spiral, Heart, Star, Wave)
-- ============================================================

local function ResamplePolyline(pts, count, closed)
	local out = {}
	local n = #pts
	if n == 0 or count < 1 then return out end
	if n == 1 then
		for i = 1, count do
			table.insert(out, { x = pts[1].x, y = pts[1].y, z = 0 })
		end
		return out
	end

	local segCount = closed and n or (n - 1)
	local cumLen = { [0] = 0 }
	local totalLen = 0
	for i = 1, segCount do
		local a = pts[i]
		local b = pts[(i % n) + 1]
		local dx = b.x - a.x
		local dy = b.y - a.y
		totalLen = totalLen + math.sqrt(dx * dx + dy * dy)
		cumLen[i] = totalLen
	end

	if totalLen <= 1e-8 then
		for i = 1, count do
			table.insert(out, { x = pts[1].x, y = pts[1].y, z = 0 })
		end
		return out
	end

	local segIdx = 1
	for i = 0, count - 1 do
		local target
		if closed then
			target = (i / count) * totalLen
		elseif count == 1 then
			target = totalLen * 0.5
		else
			target = (i / (count - 1)) * totalLen
		end

		while segIdx < segCount and cumLen[segIdx] < target do
			segIdx = segIdx + 1
		end
		local prevLen = cumLen[segIdx - 1]
		local segLen = cumLen[segIdx] - prevLen
		local t = (segLen > 1e-8) and ((target - prevLen) / segLen) or 0
		if t < 0 then t = 0 elseif t > 1 then t = 1 end

		local a = pts[segIdx]
		local b = pts[(segIdx % n) + 1]
		table.insert(out, {
			x = a.x + (b.x - a.x) * t,
			y = a.y + (b.y - a.y) * t,
			z = 0
		})
	end
	return out
end

-- ============================================================
-- Arrangement: Spiral (uniform arc-length Archimedean spiral)
-- ============================================================

local function ArrangeSpiral(count, turns, outerRadius, innerRadius)
	local tCount = math.max(0.25, turns or 3.0)
	local rOut = math.max(0.1, outerRadius or 4.0)
	local rIn = math.max(0.0, innerRadius or 0.3)

	local steps = math.max(240, math.floor(tCount * 90))
	local dense = {}
	local maxTheta = tCount * 2 * math.pi
	for k = 0, steps do
		local u = k / steps
		local theta = u * maxTheta
		local r = rIn + (rOut - rIn) * u
		table.insert(dense, {
			x = r * math.cos(theta),
			y = r * math.sin(theta)
		})
	end
	return ResamplePolyline(dense, count, false)
end

-- ============================================================
-- Arrangement: Heart (smooth parametric heart, 1-2 concentric strokes)
-- ============================================================

local function ArrangeHeart(count, size, strokeCount, angleDeg)
	local sz = math.max(0.1, size or 3.0)
	local strokes = math.max(1, math.min(2, math.floor((strokeCount or 1) + 0.5)))
	local rad = math.rad(angleDeg or 0)
	local cosA, sinA = math.cos(rad), math.sin(rad)

	-- Build normalized unit heart centered at (0, 0)
	local samples = 256
	local raw = {}
	local minX, maxX = math.huge, -math.huge
	local minY, maxY = math.huge, -math.huge
	for k = 0, samples - 1 do
		local t = (k / samples) * 2 * math.pi
		local s = math.sin(t)
		local x = 16 * s * s * s
		local y = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t)
		if x < minX then minX = x end
		if x > maxX then maxX = x end
		if y < minY then minY = y end
		if y > maxY then maxY = y end
		table.insert(raw, { x = x, y = y })
	end

	local cx = (minX + maxX) * 0.5
	local cy = (minY + maxY) * 0.5
	local halfMax = math.max(maxX - minX, maxY - minY) * 0.5
	if halfMax < 1e-6 then halfMax = 1 end

	local unitPts = {}
	local unitPerim = 0
	for k = 1, samples do
		unitPts[k] = {
			x = (raw[k].x - cx) / halfMax,
			y = (raw[k].y - cy) / halfMax
		}
	end
	for k = 1, samples do
		local a = unitPts[k]
		local b = unitPts[(k % samples) + 1]
		unitPerim = unitPerim + math.sqrt((b.x - a.x)^2 + (b.y - a.y)^2)
	end

	local function SampleHeartScale(scaleR, nPts)
		local scaled = {}
		for k = 1, samples do
			scaled[k] = { x = unitPts[k].x * scaleR, y = unitPts[k].y * scaleR }
		end
		return ResamplePolyline(scaled, nPts, true)
	end

	local positions = {}
	if strokes == 1 then
		positions = SampleHeartScale(sz, count)
	else
		local arcStep = (unitPerim * sz) / math.max(1, count)
		local dr = math.min(arcStep * 1.12, sz * 0.45)
		local rOut = sz + dr * 0.5
		local rIn = math.max(sz * 0.25, sz - dr * 0.5)
		local nOut = math.max(6, 2 * math.floor(((unitPerim * rOut) / arcStep) / 2 + 0.5))
		local nIn = math.max(6, 2 * math.floor(((unitPerim * rIn) / arcStep) / 2 + 0.5))
		for _, p in ipairs(SampleHeartScale(rOut, nOut)) do table.insert(positions, p) end
		for _, p in ipairs(SampleHeartScale(rIn, nIn)) do table.insert(positions, p) end
	end

	if math.abs(rad) > 1e-6 then
		for _, p in ipairs(positions) do
			local rx = p.x * cosA - p.y * sinA
			local ry = p.x * sinA + p.y * cosA
			p.x, p.y = rx, ry
		end
	end
	return positions
end

-- ============================================================
-- Arrangement: Star (3-12 pointed crisp star outline)
-- ============================================================

local function ArrangeStar(count, size, starPoints, innerRatio)
	local sz = math.max(0.1, size or 3.0)
	local pts = math.max(3, math.min(12, math.floor((starPoints or 5) + 0.5)))
	local ratio = math.max(0.15, math.min(0.9, innerRatio or 0.45))

	local verts = {}
	local totalVerts = pts * 2
	local startAngle = math.pi * 0.5
	local step = (2 * math.pi) / totalVerts
	for k = 0, totalVerts - 1 do
		local r = (k % 2 == 0) and sz or (sz * ratio)
		local a = startAngle + k * step
		table.insert(verts, {
			x = r * math.cos(a),
			y = r * math.sin(a)
		})
	end
	return ResamplePolyline(verts, count, true)
end

-- ============================================================
-- Arrangement: Wave (uniform arc-length sine wave)
-- ============================================================

local function ArrangeWave(count, length, amplitude, cycles)
	local len = math.max(0.5, length or 8.0)
	local amp = math.max(0.0, amplitude or 1.5)
	local cyc = math.max(0.25, cycles or 2.0)

	local steps = math.max(200, math.floor(cyc * 80))
	local dense = {}
	for k = 0, steps do
		local u = k / steps
		table.insert(dense, {
			x = (u - 0.5) * len,
			y = amp * math.sin(u * cyc * 2 * math.pi)
		})
	end
	return ResamplePolyline(dense, count, false)
end

-- ============================================================
-- Arrangement: Arc / Fan (open arc sweep around origin)
-- ============================================================

local function ArrangeArc(count, radius, arcAngle, startAngle)
	local r = math.max(0.1, radius or 3.0)
	local sweep = arcAngle or 180.0
	if math.abs(sweep) < 1e-4 then sweep = 180.0 end
	if sweep > 360.0 then sweep = 360.0 elseif sweep < -360.0 then sweep = -360.0 end
	local startDeg = startAngle or 0.0

	local positions = {}
	if count == 1 then
		local rad = math.rad(startDeg + sweep * 0.5)
		table.insert(positions, { x = r * math.cos(rad), y = r * math.sin(rad), z = 0 })
		return positions
	end

	local fullCircle = (math.abs(sweep) >= 359.9)
	local denom = fullCircle and count or (count - 1)
	for i = 0, count - 1 do
		local deg = startDeg + (i / denom) * sweep
		local rad = math.rad(deg)
		table.insert(positions, {
			x = r * math.cos(rad),
			y = r * math.sin(rad),
			z = 0
		})
	end
	return positions
end

-- ============================================================
-- Arrangement: Frame / Border (hollow rectangle, 1 or 2 strokes)
-- ============================================================

local function ArrangeFrame(count, width, height, strokeCount)
	local w = math.max(0.2, width or 6.0)
	local h = math.max(0.2, height or 4.0)
	local strokes = math.max(1, math.min(2, math.floor((strokeCount or 1) + 0.5)))

	local function SampleRect(rw, rh, nPts)
		local hw, hh = rw * 0.5, rh * 0.5
		local verts = {
			{ x = -hw, y =  hh },
			{ x =  hw, y =  hh },
			{ x =  hw, y = -hh },
			{ x = -hw, y = -hh },
		}
		return ResamplePolyline(verts, nPts, true)
	end

	if strokes == 1 then
		return SampleRect(w, h, count)
	end

	local perim = 2 * (w + h)
	local arcStep = perim / math.max(1, count)
	local dr = math.min(arcStep * 0.95, math.min(w, h) * 0.38)
	local wOut, hOut = w + dr, h + dr
	local wIn, hIn = math.max(0.2, w - dr), math.max(0.2, h - dr)
	local nOut = math.max(4, math.floor((2 * (wOut + hOut)) / arcStep + 0.5))
	local nIn  = math.max(4, math.floor((2 * (wIn  + hIn )) / arcStep + 0.5))

	local positions = {}
	for _, p in ipairs(SampleRect(wOut, hOut, nOut)) do table.insert(positions, p) end
	for _, p in ipairs(SampleRect(wIn,  hIn,  nIn )) do table.insert(positions, p) end
	return positions
end

-- ============================================================
-- Arrangement: Honeycomb (staggered hexagonal grid)
-- ============================================================

local function ArrangeHoneycomb(count, cols, spacingX, spacingY)
	local cCount = math.max(1, math.floor((cols or 5) + 0.5))
	local sx = math.max(0.05, spacingX or 1.5)
	local sy = math.max(0.05, spacingY or 1.3)
	local rows = math.ceil(count / cCount)

	local positions = {}
	local minX, maxX = math.huge, -math.huge
	local minY, maxY = math.huge, -math.huge
	local idx = 0
	for r = 0, rows - 1 do
		local xOff = ((r % 2) == 1) and (sx * 0.5) or 0.0
		for c = 0, cCount - 1 do
			idx = idx + 1
			if idx > count then break end
			local px = c * sx + xOff
			local py = -r * sy
			if px < minX then minX = px end
			if px > maxX then maxX = px end
			if py < minY then minY = py end
			if py > maxY then maxY = py end
			table.insert(positions, { x = px, y = py, z = 0 })
		end
		if idx > count then break end
	end

	if #positions > 0 then
		local cx = (minX + maxX) * 0.5
		local cy = (minY + maxY) * 0.5
		for _, p in ipairs(positions) do
			p.x = p.x - cx
			p.y = p.y - cy
		end
	end
	return positions
end

-- ============================================================
-- Arrangement: 3D Tunnel (ordered Z-depth stack with Twist & Helix Spread)
-- ============================================================

local function ArrangeTunnel3D(count, spacingZ, twistDeg, spreadXY)
	local dz = spacingZ or 1.0
	local twist = twistDeg or 15.0
	local spread = math.max(0.0, spreadXY or 0.0)
	local angleStep = (math.abs(twist) > 1e-4) and twist or 36.0

	local positions = {}
	for i = 0, count - 1 do
		local x, y = 0.0, 0.0
		if spread > 1e-6 then
			local rad = math.rad(i * angleStep)
			x = spread * math.cos(rad)
			y = spread * math.sin(rad)
		end
		table.insert(positions, {
			x = x,
			y = y,
			z = -i * dz,
			rotZ = i * twist,
		})
	end

	-- Ensure front-to-back Z stack order (+Z closest to camera -> top of group)
	table.sort(positions, function(a, b)
		return (a.z or 0) > (b.z or 0)
	end)
	return positions
end
-- ============================================================
-- Parametric Vector Font (ASCII + Symbols + Vietnamese UTF-8)
-- ============================================================

local function VL(x0, y0, x1, y1) return {"L", x0, y0, x1, y1} end
local function VA(cx, cy, rx, ry, a0, a1) return {"A", cx, cy, rx, ry, a0, a1} end
local function VC(x0, y0, x1, y1, x2, y2, x3, y3) return {"C", x0, y0, x1, y1, x2, y2, x3, y3} end
local function VDOT(x, y) return {"DOT", x, y} end
local function VP(...) return { closed = false, segs = { ... } } end
local function VPC(...) return { closed = true, segs = { ... } } end

local VFONT = {
	-- Letters A-Z & Vietnamese Đ
	["A"] = {1.00, {
		VP(VL(0.05, 0.0, 0.50, 1.0)),
		VP(VL(0.95, 0.0, 0.50, 1.0)),
		VP(VL(0.22, 0.34, 0.78, 0.34)),
	}},
	["B"] = {0.95, {
		VP(VL(0.08, 0.0, 0.08, 1.0), VL(0.08, 1.0, 0.48, 1.0), VA(0.48, 0.76, 0.38, 0.24, 90, -90), VL(0.48, 0.52, 0.08, 0.52)),
		VP(VL(0.48, 0.52, 0.50, 0.52), VA(0.50, 0.26, 0.42, 0.26, 90, -90), VL(0.50, 0.0, 0.08, 0.0)),
	}},
	["C"] = {0.95, {
		VP(VA(0.52, 0.50, 0.46, 0.50, 40, 320)),
	}},
	["D"] = {1.00, {
		VPC(VL(0.08, 0.0, 0.08, 1.0), VL(0.08, 1.0, 0.44, 1.0), VA(0.44, 0.50, 0.50, 0.50, 90, -90), VL(0.44, 0.0, 0.08, 0.0)),
	}},
	["Đ"] = {1.05, {
		VPC(VL(0.16, 0.0, 0.16, 1.0), VL(0.16, 1.0, 0.50, 1.0), VA(0.50, 0.50, 0.48, 0.50, 90, -90), VL(0.50, 0.0, 0.16, 0.0)),
		VP(VL(0.00, 0.52, 0.48, 0.52)),
	}},
	["E"] = {0.88, {
		VP(VL(0.84, 1.0, 0.08, 1.0), VL(0.08, 1.0, 0.08, 0.0), VL(0.08, 0.0, 0.84, 0.0)),
		VP(VL(0.08, 0.52, 0.72, 0.52)),
	}},
	["F"] = {0.85, {
		VP(VL(0.82, 1.0, 0.08, 1.0), VL(0.08, 1.0, 0.08, 0.0)),
		VP(VL(0.08, 0.52, 0.70, 0.52)),
	}},
	["G"] = {1.00, {
		VP(VA(0.52, 0.50, 0.46, 0.50, 38, 360), VL(0.98, 0.50, 0.56, 0.50)),
	}},
	["H"] = {0.95, {
		VP(VL(0.08, 0.0, 0.08, 1.0)),
		VP(VL(0.87, 0.0, 0.87, 1.0)),
		VP(VL(0.08, 0.52, 0.87, 0.52)),
	}},
	["I"] = {0.62, {
		VP(VL(0.06, 1.0, 0.56, 1.0)),
		VP(VL(0.31, 1.0, 0.31, 0.0)),
		VP(VL(0.06, 0.0, 0.56, 0.0)),
	}},
	["J"] = {0.82, {
		VP(VL(0.74, 1.0, 0.74, 0.30), VA(0.40, 0.30, 0.34, 0.30, 0, -175)),
	}},
	["K"] = {0.95, {
		VP(VL(0.08, 0.0, 0.08, 1.0)),
		VP(VL(0.88, 1.0, 0.08, 0.44)),
		VP(VL(0.32, 0.60, 0.90, 0.0)),
	}},
	["L"] = {0.85, {
		VP(VL(0.08, 1.0, 0.08, 0.0), VL(0.08, 0.0, 0.82, 0.0)),
	}},
	["M"] = {1.18, {
		VP(VL(0.06, 0.0, 0.06, 1.0)),
		VP(VL(1.12, 0.0, 1.12, 1.0)),
		VP(VL(0.06, 1.0, 0.59, 0.28)),
		VP(VL(1.12, 1.0, 0.59, 0.28)),
	}},
	["N"] = {0.98, {
		VP(VL(0.08, 0.0, 0.08, 1.0)),
		VP(VL(0.90, 0.0, 0.90, 1.0)),
		VP(VL(0.08, 1.0, 0.90, 0.0)),
	}},
	["O"] = {1.00, {
		VPC(VA(0.50, 0.50, 0.46, 0.50, 0, 360)),
	}},
	["P"] = {0.92, {
		VP(VL(0.08, 0.0, 0.08, 1.0), VL(0.08, 1.0, 0.48, 1.0), VA(0.48, 0.74, 0.38, 0.26, 90, -90), VL(0.48, 0.48, 0.08, 0.48)),
	}},
	["Q"] = {1.02, {
		VPC(VA(0.50, 0.50, 0.46, 0.50, 0, 360)),
		VP(VL(0.62, 0.26, 0.98, -0.04)),
	}},
	["R"] = {0.95, {
		VP(VL(0.08, 0.0, 0.08, 1.0), VL(0.08, 1.0, 0.48, 1.0), VA(0.48, 0.74, 0.38, 0.26, 90, -90), VL(0.48, 0.48, 0.08, 0.48)),
		VP(VL(0.50, 0.48, 0.90, 0.0)),
	}},
	["S"] = {0.92, {
		VP(VA(0.46, 0.76, 0.38, 0.24, 30, 270), VA(0.46, 0.26, 0.40, 0.26, 90, -155)),
	}},
	["T"] = {0.92, {
		VP(VL(0.04, 1.0, 0.88, 1.0)),
		VP(VL(0.46, 1.0, 0.46, 0.0)),
	}},
	["U"] = {0.95, {
		VP(VL(0.08, 1.0, 0.08, 0.34), VA(0.475, 0.34, 0.395, 0.34, 180, 360), VL(0.87, 0.34, 0.87, 1.0)),
	}},
	["V"] = {1.00, {
		VP(VL(0.05, 1.0, 0.50, 0.0)),
		VP(VL(0.95, 1.0, 0.50, 0.0)),
	}},
	["W"] = {1.28, {
		VP(VL(0.05, 1.0, 0.30, 0.0)),
		VP(VL(1.23, 1.0, 0.98, 0.0)),
		VP(VL(0.30, 0.0, 0.64, 0.72)),
		VP(VL(0.98, 0.0, 0.64, 0.72)),
	}},
	["X"] = {0.95, {
		VP(VL(0.06, 1.0, 0.89, 0.0)),
		VP(VL(0.89, 1.0, 0.06, 0.0)),
	}},
	["Y"] = {0.95, {
		VP(VL(0.475, 0.0, 0.475, 0.48)),
		VP(VL(0.06, 1.0, 0.475, 0.48)),
		VP(VL(0.89, 1.0, 0.475, 0.48)),
	}},
	["Z"] = {0.92, {
		VP(VL(0.06, 1.0, 0.86, 1.0)),
		VP(VL(0.06, 0.0, 0.86, 0.0)),
		VP(VL(0.86, 1.0, 0.06, 0.0)),
	}},
	-- Digits 0-9
	["0"] = {0.95, {
		VPC(VA(0.475, 0.50, 0.41, 0.50, 0, 360)),
		VP(VL(0.22, 0.22, 0.73, 0.78)),
	}},
	["1"] = {0.70, {
		VP(VL(0.38, 0.0, 0.38, 1.0)),
		VP(VL(0.10, 0.0, 0.64, 0.0)),
		VP(VL(0.14, 0.80, 0.38, 1.0)),
	}},
	["2"] = {0.95, {
		VP(VL(0.08, 0.0, 0.90, 0.0)),
		VP(VA(0.48, 0.73, 0.40, 0.27, 165, -20), VC(0.855, 0.638, 0.78, 0.42, 0.28, 0.24, 0.08, 0.0)),
	}},
	["3"] = {0.92, {
		VP(VA(0.44, 0.76, 0.38, 0.24, 150, -90)),
		VP(VA(0.44, 0.26, 0.42, 0.26, 90, -155)),
	}},
	["4"] = {0.95, {
		VP(VL(0.68, 0.0, 0.68, 1.0)),
		VP(VL(0.06, 0.32, 0.90, 0.32)),
		VP(VL(0.68, 1.0, 0.06, 0.32)),
	}},
	["5"] = {0.92, {
		VP(VL(0.84, 1.0, 0.14, 1.0), VL(0.14, 1.0, 0.12, 0.56), VA(0.46, 0.31, 0.40, 0.31, 130, -155)),
	}},
	["6"] = {0.92, {
		VP(VA(0.50, 0.50, 0.42, 0.50, 50, 270)),
		VPC(VA(0.48, 0.28, 0.40, 0.28, 0, 360)),
	}},
	["7"] = {0.90, {
		VP(VL(0.06, 1.0, 0.86, 1.0)),
		VP(VL(0.86, 1.0, 0.28, 0.0)),
	}},
	["8"] = {0.92, {
		VPC(VA(0.46, 0.76, 0.35, 0.24, 0, 360)),
		VPC(VA(0.46, 0.26, 0.41, 0.26, 0, 360)),
	}},
	["9"] = {0.92, {
		VPC(VA(0.44, 0.72, 0.40, 0.28, 0, 360)),
		VP(VA(0.42, 0.50, 0.42, 0.50, 90, -135)),
	}},
	-- Space & ALL printable ASCII punctuation / symbols
	[" "]  = {0.55, {}},
	["!"]  = {0.36, {VP(VL(0.18, 1.0, 0.18, 0.28)), VP(VDOT(0.18, 0.04))}},
	["\""] = {0.58, {VP(VL(0.18, 1.0, 0.18, 0.72)), VP(VL(0.42, 1.0, 0.42, 0.72))}},
	["#"]  = {0.95, {VP(VL(0.30, 0.0, 0.42, 1.0)), VP(VL(0.62, 0.0, 0.74, 1.0)), VP(VL(0.08, 0.68, 0.90, 0.68)), VP(VL(0.04, 0.32, 0.86, 0.32))}},
	["$"]  = {0.95, {VP(VA(0.47, 0.72, 0.36, 0.21, 30, 270), VA(0.47, 0.28, 0.38, 0.22, 90, -155)), VP(VL(0.47, 1.06, 0.47, -0.06))}},
	["%"]  = {1.05, {VP(VL(0.12, 0.0, 0.92, 1.0)), VPC(VA(0.24, 0.82, 0.16, 0.16, 0, 360)), VPC(VA(0.80, 0.18, 0.16, 0.16, 0, 360))}},
	["&"]  = {1.02, {VP(VC(0.92, 0.0, 0.22, 0.52, 0.12, 0.96, 0.46, 0.98), VC(0.46, 0.98, 0.78, 0.98, 0.76, 0.66, 0.42, 0.52), VC(0.42, 0.52, 0.04, 0.36, 0.06, 0.0, 0.46, 0.0), VC(0.46, 0.0, 0.74, 0.0, 0.86, 0.22, 0.94, 0.44))}},
	["'"]  = {0.34, {VP(VL(0.17, 1.0, 0.17, 0.72))}},
	["("]  = {0.50, {VP(VA(0.62, 0.50, 0.48, 0.56, 125, 235))}},
	[")"]  = {0.50, {VP(VA(-0.12, 0.50, 0.48, 0.56, 55, -55))}},
	["*"]  = {0.82, {VP(VL(0.41, 0.90, 0.41, 0.34)), VP(VL(0.16, 0.76, 0.66, 0.48)), VP(VL(0.16, 0.48, 0.66, 0.76))}},
	["+"]  = {0.84, {VP(VL(0.42, 0.18, 0.42, 0.82)), VP(VL(0.10, 0.50, 0.74, 0.50))}},
	[","]  = {0.34, {VP(VL(0.20, 0.14, 0.10, -0.06))}},
	["-"]  = {0.72, {VP(VL(0.10, 0.50, 0.62, 0.50))}},
	["."]  = {0.32, {VP(VDOT(0.16, 0.05))}},
	["/"]  = {0.72, {VP(VL(0.08, 0.0, 0.64, 1.0))}},
	[":"]  = {0.34, {VP(VDOT(0.17, 0.70)), VP(VDOT(0.17, 0.16))}},
	[";"]  = {0.36, {VP(VDOT(0.18, 0.70)), VP(VL(0.20, 0.18, 0.10, -0.06))}},
	["<"]  = {0.82, {VP(VL(0.72, 0.82, 0.12, 0.50)), VP(VL(0.12, 0.50, 0.72, 0.18))}},
	["="]  = {0.84, {VP(VL(0.10, 0.64, 0.74, 0.64)), VP(VL(0.10, 0.36, 0.74, 0.36))}},
	[">"]  = {0.82, {VP(VL(0.12, 0.82, 0.72, 0.50)), VP(VL(0.72, 0.50, 0.12, 0.18))}},
	["?"]  = {0.85, {VP(VA(0.42, 0.75, 0.34, 0.25, 165, -75), VL(0.48, 0.50, 0.42, 0.28)), VP(VDOT(0.42, 0.04))}},
	["@"]  = {1.20, {
		VP(VA(0.60, 0.50, 0.54, 0.50, -35, 345)),
		VPC(VA(0.58, 0.50, 0.22, 0.22, 0, 360)),
		VP(VL(0.80, 0.70, 0.80, 0.34), VA(0.95, 0.34, 0.15, 0.14, 180, 360)),
	}},
	["["]  = {0.56, {VP(VL(0.48, 1.0, 0.16, 1.0), VL(0.16, 1.0, 0.16, 0.0), VL(0.16, 0.0, 0.48, 0.0))}},
	["\\"] = {0.72, {VP(VL(0.08, 1.0, 0.64, 0.0))}},
	["]"]  = {0.56, {VP(VL(0.08, 1.0, 0.40, 1.0), VL(0.40, 1.0, 0.40, 0.0), VL(0.40, 0.0, 0.08, 0.0))}},
	["^"]  = {0.80, {VP(VL(0.12, 0.66, 0.40, 1.0)), VP(VL(0.40, 1.0, 0.68, 0.66))}},
	["_"]  = {0.86, {VP(VL(0.04, 0.0, 0.82, 0.0))}},
	["`"]  = {0.48, {VP(VL(0.12, 1.0, 0.36, 0.76))}},
	["{"]  = {0.62, {VP(VA(0.50, 0.84, 0.22, 0.16, 90, 180), VL(0.28, 0.84, 0.28, 0.62), VA(0.10, 0.62, 0.18, 0.12, 0, -90)), VP(VA(0.10, 0.38, 0.18, 0.12, 90, 0), VL(0.28, 0.38, 0.28, 0.16), VA(0.50, 0.16, 0.22, 0.16, 180, 270))}},
	["|"]  = {0.36, {VP(VL(0.18, 1.0, 0.18, 0.0))}},
	["}"]  = {0.62, {VP(VA(0.12, 0.84, 0.22, 0.16, 90, 0), VL(0.34, 0.84, 0.34, 0.62), VA(0.52, 0.62, 0.18, 0.12, 180, 270)), VP(VA(0.52, 0.38, 0.18, 0.12, 90, 180), VL(0.34, 0.38, 0.34, 0.16), VA(0.12, 0.16, 0.22, 0.16, 0, -90))}},
	["~"]  = {0.90, {VP(VC(0.06, 0.50, 0.30, 0.78, 0.60, 0.22, 0.84, 0.50))}},
	-- Extra common Unicode symbols
	["–"]  = {0.72, {VP(VL(0.10, 0.50, 0.62, 0.50))}},
	["—"]  = {0.98, {VP(VL(0.04, 0.50, 0.94, 0.50))}},
	["…"]  = {0.88, {VP(VDOT(0.14, 0.06)), VP(VDOT(0.44, 0.06)), VP(VDOT(0.74, 0.06))}},
	["×"]  = {0.82, {VP(VL(0.14, 0.78, 0.68, 0.22)), VP(VL(0.68, 0.78, 0.14, 0.22))}},
	["÷"]  = {0.84, {VP(VL(0.10, 0.50, 0.74, 0.50)), VP(VDOT(0.42, 0.78)), VP(VDOT(0.42, 0.22))}},
	["°"]  = {0.56, {VPC(VA(0.28, 0.84, 0.16, 0.16, 0, 360))}},
	["•"]  = {0.56, {VPC(VA(0.28, 0.50, 0.15, 0.15, 0, 360))}},
	["♥"]  = {1.05, {VPC(VC(0.52, 0.0, 0.0, 0.34, 0.0, 0.98, 0.30, 0.98), VC(0.30, 0.98, 0.46, 0.98, 0.52, 0.80, 0.52, 0.74), VC(0.52, 0.74, 0.52, 0.80, 0.58, 0.98, 0.74, 0.98), VC(0.74, 0.98, 1.04, 0.98, 1.04, 0.34, 0.52, 0.0))}},
	["❤"]  = {1.05, {VPC(VC(0.52, 0.0, 0.0, 0.34, 0.0, 0.98, 0.30, 0.98), VC(0.30, 0.98, 0.46, 0.98, 0.52, 0.80, 0.52, 0.74), VC(0.52, 0.74, 0.52, 0.80, 0.58, 0.98, 0.74, 0.98), VC(0.74, 0.98, 1.04, 0.98, 1.04, 0.34, 0.52, 0.0))}},
	["★"]  = {1.04, {VPC(VL(0.52, 1.0, 0.65, 0.64), VL(0.65, 0.64, 1.02, 0.62), VL(1.02, 0.62, 0.73, 0.38), VL(0.73, 0.38, 0.83, 0.02), VL(0.83, 0.02, 0.52, 0.24), VL(0.52, 0.24, 0.21, 0.02), VL(0.21, 0.02, 0.31, 0.38), VL(0.31, 0.38, 0.02, 0.62), VL(0.02, 0.62, 0.39, 0.64), VL(0.39, 0.64, 0.52, 1.0))}},
}

-- Unicode smart quote aliases
local CHAR_ALIAS = {
	["“"] = "\"", ["”"] = "\"",
	["‘"] = "'",  ["’"] = "'",
	["đ"] = "Đ",  ["Đ"] = "Đ",
}

-- Vietnamese precomposed UTF-8 character decomposition -> { base, mod, tone }
-- mod: "hat" (^), "breve" (˘), "horn" (ơ/ư)
-- tone: "acute" (sắc), "grave" (huyền), "hook" (hỏi), "tilde" (ngã), "dot" (nặng)
local VIET_MAP = {
	-- A
	["Á"] = {"A", nil, "acute"}, ["á"] = {"A", nil, "acute"},
	["À"] = {"A", nil, "grave"}, ["à"] = {"A", nil, "grave"},
	["Ả"] = {"A", nil, "hook"},  ["ả"] = {"A", nil, "hook"},
	["Ã"] = {"A", nil, "tilde"}, ["ã"] = {"A", nil, "tilde"},
	["Ạ"] = {"A", nil, "dot"},   ["ạ"] = {"A", nil, "dot"},
	-- Ă
	["Ă"] = {"A", "breve", nil},     ["ă"] = {"A", "breve", nil},
	["Ắ"] = {"A", "breve", "acute"}, ["ắ"] = {"A", "breve", "acute"},
	["Ằ"] = {"A", "breve", "grave"}, ["ằ"] = {"A", "breve", "grave"},
	["Ẳ"] = {"A", "breve", "hook"},  ["ẳ"] = {"A", "breve", "hook"},
	["Ẵ"] = {"A", "breve", "tilde"}, ["ẵ"] = {"A", "breve", "tilde"},
	["Ặ"] = {"A", "breve", "dot"},   ["ặ"] = {"A", "breve", "dot"},
	-- Â
	["Â"] = {"A", "hat", nil},     ["â"] = {"A", "hat", nil},
	["Ấ"] = {"A", "hat", "acute"}, ["ấ"] = {"A", "hat", "acute"},
	["Ầ"] = {"A", "hat", "grave"}, ["ầ"] = {"A", "hat", "grave"},
	["Ẩ"] = {"A", "hat", "hook"},  ["ẩ"] = {"A", "hat", "hook"},
	["Ẫ"] = {"A", "hat", "tilde"}, ["ẫ"] = {"A", "hat", "tilde"},
	["Ậ"] = {"A", "hat", "dot"},   ["ậ"] = {"A", "hat", "dot"},
	-- E
	["É"] = {"E", nil, "acute"}, ["é"] = {"E", nil, "acute"},
	["È"] = {"E", nil, "grave"}, ["è"] = {"E", nil, "grave"},
	["Ẻ"] = {"E", nil, "hook"},  ["ẻ"] = {"E", nil, "hook"},
	["Ẽ"] = {"E", nil, "tilde"}, ["ẽ"] = {"E", nil, "tilde"},
	["Ẹ"] = {"E", nil, "dot"},   ["ẹ"] = {"E", nil, "dot"},
	-- Ê
	["Ê"] = {"E", "hat", nil},     ["ê"] = {"E", "hat", nil},
	["Ế"] = {"E", "hat", "acute"}, ["ế"] = {"E", "hat", "acute"},
	["Ề"] = {"E", "hat", "grave"}, ["ề"] = {"E", "hat", "grave"},
	["Ể"] = {"E", "hat", "hook"},  ["ể"] = {"E", "hat", "hook"},
	["Ễ"] = {"E", "hat", "tilde"}, ["ễ"] = {"E", "hat", "tilde"},
	["Ệ"] = {"E", "hat", "dot"},   ["ệ"] = {"E", "hat", "dot"},
	-- I
	["Í"] = {"I", nil, "acute"}, ["í"] = {"I", nil, "acute"},
	["Ì"] = {"I", nil, "grave"}, ["ì"] = {"I", nil, "grave"},
	["Ỉ"] = {"I", nil, "hook"},  ["ỉ"] = {"I", nil, "hook"},
	["Ĩ"] = {"I", nil, "tilde"}, ["ĩ"] = {"I", nil, "tilde"},
	["Ị"] = {"I", nil, "dot"},   ["ị"] = {"I", nil, "dot"},
	-- O
	["Ó"] = {"O", nil, "acute"}, ["ó"] = {"O", nil, "acute"},
	["Ò"] = {"O", nil, "grave"}, ["ò"] = {"O", nil, "grave"},
	["Ỏ"] = {"O", nil, "hook"},  ["ỏ"] = {"O", nil, "hook"},
	["Õ"] = {"O", nil, "tilde"}, ["õ"] = {"O", nil, "tilde"},
	["Ọ"] = {"O", nil, "dot"},   ["ọ"] = {"O", nil, "dot"},
	-- Ô
	["Ô"] = {"O", "hat", nil},     ["ô"] = {"O", "hat", nil},
	["Ố"] = {"O", "hat", "acute"}, ["ố"] = {"O", "hat", "acute"},
	["Ồ"] = {"O", "hat", "grave"}, ["ồ"] = {"O", "hat", "grave"},
	["Ổ"] = {"O", "hat", "hook"},  ["ổ"] = {"O", "hat", "hook"},
	["Ỗ"] = {"O", "hat", "tilde"}, ["ỗ"] = {"O", "hat", "tilde"},
	["Ộ"] = {"O", "hat", "dot"},   ["ộ"] = {"O", "hat", "dot"},
	-- Ơ
	["Ơ"] = {"O", "horn", nil},     ["ơ"] = {"O", "horn", nil},
	["Ớ"] = {"O", "horn", "acute"}, ["ớ"] = {"O", "horn", "acute"},
	["Ờ"] = {"O", "horn", "grave"}, ["ờ"] = {"O", "horn", "grave"},
	["Ở"] = {"O", "horn", "hook"},  ["ở"] = {"O", "horn", "hook"},
	["Ỡ"] = {"O", "horn", "tilde"}, ["ỡ"] = {"O", "horn", "tilde"},
	["Ợ"] = {"O", "horn", "dot"},   ["ợ"] = {"O", "horn", "dot"},
	-- U
	["Ú"] = {"U", nil, "acute"}, ["ú"] = {"U", nil, "acute"},
	["Ù"] = {"U", nil, "grave"}, ["ù"] = {"U", nil, "grave"},
	["Ủ"] = {"U", nil, "hook"},  ["ủ"] = {"U", nil, "hook"},
	["Ũ"] = {"U", nil, "tilde"}, ["ũ"] = {"U", nil, "tilde"},
	["Ụ"] = {"U", nil, "dot"},   ["ụ"] = {"U", nil, "dot"},
	-- Ư
	["Ư"] = {"U", "horn", nil},     ["ư"] = {"U", "horn", nil},
	["Ứ"] = {"U", "horn", "acute"}, ["ứ"] = {"U", "horn", "acute"},
	["Ừ"] = {"U", "horn", "grave"}, ["ừ"] = {"U", "horn", "grave"},
	["Ử"] = {"U", "horn", "hook"},  ["ử"] = {"U", "horn", "hook"},
	["Ữ"] = {"U", "horn", "tilde"}, ["ữ"] = {"U", "horn", "tilde"},
	["Ự"] = {"U", "horn", "dot"},   ["ự"] = {"U", "horn", "dot"},
	-- Y
	["Ý"] = {"Y", nil, "acute"}, ["ý"] = {"Y", nil, "acute"},
	["Ỳ"] = {"Y", nil, "grave"}, ["ỳ"] = {"Y", nil, "grave"},
	["Ỷ"] = {"Y", nil, "hook"},  ["ỷ"] = {"Y", nil, "hook"},
	["Ỹ"] = {"Y", nil, "tilde"}, ["ỹ"] = {"Y", nil, "tilde"},
	["Ỵ"] = {"Y", nil, "dot"},   ["ỵ"] = {"Y", nil, "dot"},
}

-- Combining UTF-8 diacritics (NFD support)
local COMBINING_MAP = {
	["\204\128"] = { kind = "tone", val = "grave" }, -- U+0300
	["\204\129"] = { kind = "tone", val = "acute" }, -- U+0301
	["\204\130"] = { kind = "mod",  val = "hat"   }, -- U+0302
	["\204\131"] = { kind = "tone", val = "tilde" }, -- U+0303
	["\204\134"] = { kind = "mod",  val = "breve" }, -- U+0306
	["\204\137"] = { kind = "tone", val = "hook"  }, -- U+0309
	["\204\155"] = { kind = "mod",  val = "horn"  }, -- U+031B
	["\204\163"] = { kind = "tone", val = "dot"   }, -- U+0323
}

-- Build smooth vector diacritic paths relative to character width w
local function BuildDiacriticPaths(w, mod, tone)
	local paths = {}
	local mid = w * 0.5
	local hasTopMod = (mod == "hat" or mod == "breve")

	if mod == "hat" then
		table.insert(paths, VP(VL(mid - 0.24, 1.14, mid, 1.34)))
		table.insert(paths, VP(VL(mid, 1.34, mid + 0.24, 1.14)))
	elseif mod == "breve" then
		table.insert(paths, VP(VA(mid, 1.34, 0.22, 0.18, 200, 340)))
	elseif mod == "horn" then
		table.insert(paths, VP(VA(w - 0.02, 0.92, 0.17, 0.16, -30, 130)))
	end

	if tone == "dot" then
		table.insert(paths, VP(VDOT(mid, -0.20)))
	elseif tone ~= nil then
		local dy = hasTopMod and 0.30 or 0.0
		if tone == "acute" then
			table.insert(paths, VP(VL(mid - 0.06, 1.14 + dy, mid + 0.20, 1.36 + dy)))
		elseif tone == "grave" then
			table.insert(paths, VP(VL(mid + 0.06, 1.14 + dy, mid - 0.20, 1.36 + dy)))
		elseif tone == "hook" then
			table.insert(paths, VP(VA(mid, 1.24 + dy, 0.13, 0.11, 150, -90)))
		elseif tone == "tilde" then
			table.insert(paths, VP(VC(mid - 0.24, 1.18 + dy, mid - 0.08, 1.38 + dy, mid + 0.08, 1.06 + dy, mid + 0.24, 1.26 + dy)))
		end
	end

	return paths
end

-- ============================================================
-- Vector Curve Sampling & Parallel Offset Engine
-- ============================================================

local function DensifySegment(seg, sx, sy)
	local k = seg[1]
	if k == "L" then
		local x0, y0, x1, y1 = seg[2] * sx, seg[3] * sy, seg[4] * sx, seg[5] * sy
		local dist = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
		local n = math.max(2, math.ceil(dist * 3))
		local pts = {}
		for i = 0, n do
			local t = i / n
			table.insert(pts, { x0 + (x1 - x0) * t, y0 + (y1 - y0) * t })
		end
		return pts
	elseif k == "A" then
		local cx, cy, rx, ry, a0, a1 = seg[2] * sx, seg[3] * sy, seg[4] * sx, seg[5] * sy, seg[6], seg[7]
		local n = math.max(14, math.floor(math.abs(a1 - a0) / 5))
		local pts = {}
		for i = 0, n do
			local rad = math.rad(a0 + (a1 - a0) * (i / n))
			table.insert(pts, { cx + rx * math.cos(rad), cy + ry * math.sin(rad) })
		end
		return pts
	elseif k == "C" then
		local x0, y0 = seg[2] * sx, seg[3] * sy
		local x1, y1 = seg[4] * sx, seg[5] * sy
		local x2, y2 = seg[6] * sx, seg[7] * sy
		local x3, y3 = seg[8] * sx, seg[9] * sy
		local n = 40
		local pts = {}
		for i = 0, n do
			local t = i / n
			local mt = 1 - t
			local x = mt^3 * x0 + 3 * mt^2 * t * x1 + 3 * mt * t^2 * x2 + t^3 * x3
			local y = mt^3 * y0 + 3 * mt^2 * t * y1 + 3 * mt * t^2 * y2 + t^3 * y3
			table.insert(pts, { x, y })
		end
		return pts
	end
	return {}
end

local function OffsetPolyline(pts, offset, closed)
	if #pts < 2 or offset == 0 then return pts end
	local clean = { pts[1] }
	for i = 2, #pts do
		local prev = clean[#clean]
		local dx, dy = pts[i][1] - prev[1], pts[i][2] - prev[2]
		if math.sqrt(dx * dx + dy * dy) > 1e-4 then
			table.insert(clean, pts[i])
		end
	end
	if closed and #clean > 2 then
		local dx, dy = clean[1][1] - clean[#clean][1], clean[1][2] - clean[#clean][2]
		if math.sqrt(dx * dx + dy * dy) < 1e-3 then table.remove(clean) end
	end
	local n = #clean
	if n < 2 then return clean end

	local out = {}
	for i = 1, n do
		local pPrev = closed and clean[((i - 2) % n) + 1] or (i > 1 and clean[i - 1] or nil)
		local pCurr = clean[i]
		local pNext = closed and clean[(i % n) + 1] or (i < n and clean[i + 1] or nil)
		local n1x, n1y, n2x, n2y
		if pPrev then
			local dx, dy = pCurr[1] - pPrev[1], pCurr[2] - pPrev[2]
			local len = math.sqrt(dx * dx + dy * dy)
			if len > 1e-6 then n1x, n1y = -dy / len, dx / len end
		end
		if pNext then
			local dx, dy = pNext[1] - pCurr[1], pNext[2] - pCurr[2]
			local len = math.sqrt(dx * dx + dy * dy)
			if len > 1e-6 then n2x, n2y = -dy / len, dx / len end
		end
		if n1x and n2x then
			local mx, my = n1x + n2x, n1y + n2y
			local mLen = math.sqrt(mx * mx + my * my)
			if mLen > 1e-4 then
				mx, my = mx / mLen, my / mLen
				local dot = mx * n1x + my * n1y
				local miter = (dot >= 0.68) and (1.0 / dot) or 1.0
				table.insert(out, { pCurr[1] + mx * offset * miter, pCurr[2] + my * offset * miter })
			else
				table.insert(out, { pCurr[1] + n1x * offset, pCurr[2] + n1y * offset })
			end
		elseif n1x then
			table.insert(out, { pCurr[1] + n1x * offset, pCurr[2] + n1y * offset })
		elseif n2x then
			table.insert(out, { pCurr[1] + n2x * offset, pCurr[2] + n2y * offset })
		else
			table.insert(out, pCurr)
		end
	end
	return out
end

local function ResamplePolyline(pts, step, closed)
	if #pts < 2 then return pts end
	local work = {}
	for i = 1, #pts do work[i] = pts[i] end
	if closed then table.insert(work, pts[1]) end

	local cum = { 0.0 }
	for i = 2, #work do
		local dx, dy = work[i][1] - work[i - 1][1], work[i][2] - work[i - 1][2]
		cum[i] = cum[i - 1] + math.sqrt(dx * dx + dy * dy)
	end
	local total = cum[#cum]
	if total < 1e-6 then return { work[1] } end

	local targets = {}
	if closed then
		local n = math.max(4, math.floor(total / step + 0.5))
		for i = 0, n - 1 do table.insert(targets, i * total / n) end
	else
		local n = math.max(1, math.floor(total / step + 0.5))
		for i = 0, n do table.insert(targets, i * total / n) end
	end

	local out = {}
	local j = 1
	for _, d in ipairs(targets) do
		while j < #cum - 1 and cum[j + 1] < d do j = j + 1 end
		local seg = cum[j + 1] - cum[j]
		local t = (seg < 1e-9) and 0.0 or ((d - cum[j]) / seg)
		table.insert(out, {
			work[j][1] + (work[j + 1][1] - work[j][1]) * t,
			work[j][2] + (work[j + 1][2] - work[j][2]) * t
		})
	end
	return out
end

-- ============================================================
-- Arrangement: Text Shape (UTF-8 aware, smooth vector curves, Stroke 1 or 2)
-- ============================================================

local function TokenizeLine(str)
	local tokens = {}
	for raw in string.gmatch(str, "[%z\1-\127\194-\244][\128-\191]*") do
		local comb = COMBINING_MAP[raw]
		if comb and #tokens > 0 then
			local prev = tokens[#tokens]
			if comb.kind == "mod" then
				prev.mod = comb.val
			elseif comb.kind == "tone" then
				prev.tone = comb.val
			end
		elseif raw ~= "\239\184\143" then -- ignore variation selector U+FE0F
			local mapped = VIET_MAP[raw]
			if mapped then
				table.insert(tokens, { base = mapped[1], mod = mapped[2], tone = mapped[3] })
			else
				local ch = CHAR_ALIAS[raw] or raw
				if #ch == 1 then ch = string.upper(ch) end
				table.insert(tokens, { base = ch, mod = nil, tone = nil })
			end
		end
	end
	return tokens
end

local function TrimTokens(tks)
	local s, e = 1, #tks
	while s <= e and tks[s].base == " " do s = s + 1 end
	while e >= s and tks[e].base == " " do e = e - 1 end
	local out = {}
	for i = s, e do table.insert(out, tks[i]) end
	return out
end

local function RenderPathsIntoChar(charPts, paths, sx, sy, offsets, minDist)
	for _, path in ipairs(paths) do
		local segs = path.segs
		if #segs == 1 and segs[1][1] == "DOT" then
			local dx, dy = segs[1][2] * sx, segs[1][3] * sy
			if #offsets == 1 then
				table.insert(charPts, { dx, dy })
			else
				for _, ox in ipairs({ -0.45, 0.45 }) do
					for _, oy in ipairs({ -0.45, 0.45 }) do
						table.insert(charPts, { dx + ox, dy + oy })
					end
				end
			end
		else
			local dense = {}
			for _, seg in ipairs(segs) do
				local spts = DensifySegment(seg, sx, sy)
				local startIdx = 1
				if #dense > 0 and #spts > 0 then
					local dx = dense[#dense][1] - spts[1][1]
					local dy = dense[#dense][2] - spts[1][2]
					if math.sqrt(dx * dx + dy * dy) < 1e-3 then startIdx = 2 end
				end
				for i = startIdx, #spts do table.insert(dense, spts[i]) end
			end
			for _, off in ipairs(offsets) do
				local offPts = OffsetPolyline(dense, off, path.closed)
				local track = ResamplePolyline(offPts, 1.0, path.closed)
				local added = {}
				for _, p in ipairs(track) do
					local ok = true
					for _, q in ipairs(charPts) do
						local dx, dy = p[1] - q[1], p[2] - q[2]
						if dx * dx + dy * dy < minDist * minDist then
							ok = false
							break
						end
					end
					if ok then table.insert(added, p) end
				end
				for _, p in ipairs(added) do table.insert(charPts, p) end
			end
		end
	end
end

local function ArrangeText(text, charScale, charGap, strokeCount)
	local positions = {}
	local S = math.max(1, math.min(2, math.floor((strokeCount or 1) + 0.5)))

	-- Vector glyph metrics (uniform spacing scaled by charScale)
	local sx = (S == 1) and 4.6 or 8.4
	local sy = (S == 1) and 6.4 or 11.4
	local gap = ((S == 1) and 1.7 or 2.8) * math.max(0.0, charGap or 1.0)
	local lineStepY = (sy + ((S == 1) and 3.0 or 4.6)) * charScale
	local baseOffsets = (S == 1) and { 0.0 } or { 0.5, -0.5 }
	local diacOffsets = (S == 1) and { 0.0 } or { 0.42, -0.42 }

	-- Support line breaks directly in Text via '/', '|', literal '\n', or newline ('\/' = literal '/')
	local SLASH_ESC = "\1"
	local normalized = string.gsub(text or "", "\r\n", "\n")
	normalized = string.gsub(normalized, "\r", "\n")
	normalized = string.gsub(normalized, "\\/", SLASH_ESC)
	normalized = string.gsub(normalized, "\\n", "\n")

	local rawLines = {}
	local start = 1
	while true do
		local sep = string.find(normalized, "[/|\n]", start)
		if sep then
			local lineStr = string.gsub(string.sub(normalized, start, sep - 1), SLASH_ESC, "/")
			table.insert(rawLines, lineStr)
			start = sep + 1
		else
			local lineStr = string.gsub(string.sub(normalized, start), SLASH_ESC, "/")
			table.insert(rawLines, lineStr)
			break
		end
	end

	local tokenLines = {}
	for _, rl in ipairs(rawLines) do
		table.insert(tokenLines, TrimTokens(TokenizeLine(rl)))
	end

	for li, tokens in ipairs(tokenLines) do
		local linePts = {}
		local cursorX = 0.0
		for _, tk in ipairs(tokens) do
			local entry = VFONT[tk.base]
			if entry then
				local w, paths = entry[1], entry[2]
				local charPts = {}
				if #paths > 0 then
					RenderPathsIntoChar(charPts, paths, sx, sy, baseOffsets, 0.72)
				end
				if tk.mod or tk.tone then
					local dPaths = BuildDiacriticPaths(w, tk.mod, tk.tone)
					RenderPathsIntoChar(charPts, dPaths, sx, sy, diacOffsets, 0.68)
				end
				for _, p in ipairs(charPts) do
					table.insert(linePts, {
						x = (cursorX + p[1]) * charScale,
						y = p[2] * charScale,
						z = 0
					})
				end
				local advW = w + ((tk.mod == "horn") and 0.18 or 0.0)
				cursorX = cursorX + advW * sx + gap
			else
				cursorX = cursorX + 0.55 * sx + gap
			end
		end

		-- Center each line horizontally and stack vertically
		if #linePts > 0 then
			local lMinX, lMaxX = linePts[1].x, linePts[1].x
			for _, p in ipairs(linePts) do
				if p.x < lMinX then lMinX = p.x end
				if p.x > lMaxX then lMaxX = p.x end
			end
			local lCx = (lMinX + lMaxX) / 2
			local yOff = -(li - 1) * lineStepY
			for _, p in ipairs(linePts) do
				table.insert(positions, {
					x = p.x - lCx,
					y = p.y + yOff,
					z = 0
				})
			end
		end
	end

	-- Center whole block vertically (and horizontally)
	if #positions > 0 then
		local minX, maxX = positions[1].x, positions[1].x
		local minY, maxY = positions[1].y, positions[1].y
		for _, p in ipairs(positions) do
			if p.x < minX then minX = p.x end
			if p.x > maxX then maxX = p.x end
			if p.y < minY then minY = p.y end
			if p.y > maxY then maxY = p.y end
		end
		local cx = (minX + maxX) / 2
		local cy = (minY + maxY) / 2
		for _, p in ipairs(positions) do
			p.x = p.x - cx
			p.y = p.y - cy
		end
	end

	return positions
end

-- ============================================================
-- Dialog
-- ============================================================

local CZ_ClonerProDialog = {}

-- Message IDs
local MSG_BASE_CLONE = MOHO.MSG_BASE
local MSG_MODE       = MSG_BASE_CLONE + 1
local MSG_RESET      = MSG_BASE_CLONE + 30

-- Parameter definitions per mode
local MODE_PARAMS = {
	[1] = { -- Grid
		useCount = true, useText = false,
		hint = "Grid: rows auto-calculated from Columns",
		p1 = { key = "cols",        label = "Columns",      isInt = true },
		p2 = { key = "spacingX",    label = "Spacing X" },
		p3 = { key = "spacingY",    label = "Spacing Y" },
	},
	[2] = { -- Linear Row (Stroke = 1 or 2 parallel rows)
		useCount = true, useText = false,
		hint = "Linear: Stroke 1 or 2 parallel rows",
		p1 = { key = "spacingX",    label = "Spacing" },
		p2 = { key = "linearAngle", label = "Angle (deg)" },
		p3 = { key = "linearLines", label = "Stroke (1-2)", isInt = true, minVal = 1, maxVal = 2 },
	},
	[3] = { -- Circular (Stroke = 1 or 2 concentric rings)
		useCount = true, useText = false,
		hint = "Circular: Stroke 1 or 2 concentric rings",
		p1 = { key = "radius",      label = "Radius" },
		p2 = { key = "circStart",   label = "Start Angle" },
		p3 = { key = "circRings",   label = "Stroke (1-2)", isInt = true, minVal = 1, maxVal = 2 },
	},
	[4] = { -- Random Scatter (anti-overlap 2D)
		useCount = true, useText = false,
		hint = "Random 2D scatter with auto anti-overlap",
		p1 = { key = "rangeX",      label = "Range X" },
		p2 = { key = "rangeY",      label = "Range Y" },
		p3 = nil,
	},
	[5] = { -- 3D Scatter (anti-overlap 3D + Z depth sort)
		useCount = true, useText = false,
		hint = "Random 3D scatter with anti-overlap & Z sort",
		p1 = { key = "rangeX",      label = "Range X" },
		p2 = { key = "rangeY",      label = "Range Y" },
		p3 = { key = "rangeZ",      label = "Range Z" },
	},
	[6] = { -- Text Shape (Stroke = 1 or 2 smooth bold; use '/' or '|' in Text for multi-line)
		useCount = false, useText = true,
		hint = "Tip: use / for new line (e.g. MOHO/2D)",
		p1 = { key = "charScale",   label = "Char Scale" },
		p2 = { key = "textStroke",  label = "Stroke (1-2)", isInt = true, minVal = 1, maxVal = 2 },
		p3 = { key = "textGap",     label = "Letter Gap",   minVal = 0.0 },
	},
	[7] = { -- Spiral
		useCount = true, useText = false,
		hint = "Spiral: uniform spacing along spiral curve",
		p1 = { key = "spiralTurns", label = "Turns",        minVal = 0.25 },
		p2 = { key = "spiralOuter", label = "Outer Radius", minVal = 0.1 },
		p3 = { key = "spiralInner", label = "Inner Radius", minVal = 0.0 },
	},
	[8] = { -- Heart
		useCount = true, useText = false,
		hint = "Heart: Stroke 1 or 2 smooth heart outlines",
		p1 = { key = "heartSize",   label = "Size",         minVal = 0.1 },
		p2 = { key = "heartStroke", label = "Stroke (1-2)", isInt = true, minVal = 1, maxVal = 2 },
		p3 = { key = "heartAngle",  label = "Angle (deg)" },
	},
	[9] = { -- Star
		useCount = true, useText = false,
		hint = "Star: 3-12 pointed star outline",
		p1 = { key = "starSize",    label = "Size",         minVal = 0.1 },
		p2 = { key = "starPoints",  label = "Points",       isInt = true, minVal = 3, maxVal = 12 },
		p3 = { key = "starInner",   label = "Inner Ratio",  minVal = 0.15, maxVal = 0.9 },
	},
	[10] = { -- Wave
		useCount = true, useText = false,
		hint = "Wave: uniform spacing along sine wave",
		p1 = { key = "waveLen",     label = "Length",       minVal = 0.5 },
		p2 = { key = "waveAmp",     label = "Amplitude",    minVal = 0.0 },
		p3 = { key = "waveCycles",  label = "Cycles",       minVal = 0.25 },
	},
	[11] = { -- Arc / Fan
		useCount = true, useText = false,
		hint = "Arc / Fan: open arc sweep (180 = arch)",
		p1 = { key = "arcRadius",   label = "Radius",       minVal = 0.1 },
		p2 = { key = "arcAngle",    label = "Arc Angle" },
		p3 = { key = "arcStart",    label = "Start Angle" },
	},
	[12] = { -- Frame / Border
		useCount = true, useText = false,
		hint = "Frame: hollow rectangle border (1-2 strokes)",
		p1 = { key = "frameW",      label = "Width",        minVal = 0.2 },
		p2 = { key = "frameH",      label = "Height",       minVal = 0.2 },
		p3 = { key = "frameStroke", label = "Stroke (1-2)", isInt = true, minVal = 1, maxVal = 2 },
	},
	[13] = { -- Honeycomb
		useCount = true, useText = false,
		hint = "Honeycomb: staggered hex grid",
		p1 = { key = "hexCols",     label = "Columns",      isInt = true, minVal = 1 },
		p2 = { key = "hexSpaceX",   label = "Spacing X",    minVal = 0.05 },
		p3 = { key = "hexSpaceY",   label = "Spacing Y",    minVal = 0.05 },
	},
	[14] = { -- 3D Tunnel
		useCount = true, useText = false,
		hint = "3D Tunnel: Z depth stack with twist & spread",
		p1 = { key = "tunnelZ",     label = "Spacing Z" },
		p2 = { key = "tunnelTwist", label = "Twist (deg)" },
		p3 = { key = "tunnelSpread",label = "Spread XY",    minVal = 0.0 },
	},
}

CZ_ClonerProDialog.selectedMode = 6

local function CopyModeState(C)
	return {
		cols         = C.cols,
		spacingX     = C.spacingX,
		spacingY     = C.spacingY,
		linearAngle  = C.linearAngle,
		linearLines  = C.linearLines,
		radius       = C.radius,
		circStart    = C.circStart,
		circRings    = C.circRings,
		rangeX       = C.rangeX,
		rangeY       = C.rangeY,
		rangeZ       = C.rangeZ,
		charScale    = C.charScale,
		textStroke   = C.textStroke,
		textGap      = C.textGap,
		spiralTurns  = C.spiralTurns,
		spiralOuter  = C.spiralOuter,
		spiralInner  = C.spiralInner,
		heartSize    = C.heartSize,
		heartStroke  = C.heartStroke,
		heartAngle   = C.heartAngle,
		starSize     = C.starSize,
		starPoints   = C.starPoints,
		starInner    = C.starInner,
		waveLen      = C.waveLen,
		waveAmp      = C.waveAmp,
		waveCycles   = C.waveCycles,
		arcRadius    = C.arcRadius,
		arcAngle     = C.arcAngle,
		arcStart     = C.arcStart,
		frameW       = C.frameW,
		frameH       = C.frameH,
		frameStroke  = C.frameStroke,
		hexCols      = C.hexCols,
		hexSpaceX    = C.hexSpaceX,
		hexSpaceY    = C.hexSpaceY,
		tunnelZ      = C.tunnelZ,
		tunnelTwist  = C.tunnelTwist,
		tunnelSpread = C.tunnelSpread,
	}
end

function CZ_ClonerProDialog:new(moho, sourceCount)
	local title = (sourceCount and sourceCount > 1)
		and ("CZ Cloner Pro (" .. tostring(sourceCount) .. " sources)")
		or "CZ Cloner Pro"
	local d = LM.GUI.SimpleDialog(title, CZ_ClonerProDialog)
	local l = d:GetLayout()
	local COL_W   = 92   -- uniform width for all 3 grid columns
	local COL_GAP = 14   -- uniform gap between columns
	local FULL_W  = COL_W * 3 + COL_GAP * 2  -- 304px total aligned width
	local C = CZ_ClonerPro.cfg

	local initMode = C.mode or 6
	if initMode < 1 or initMode > NUM_MODES then initMode = 6 end
	d.selectedMode = initMode
	d.state = CopyModeState(C)

	-- Mode, clones, reset & text row
	l:PushH(LM.GUI.ALIGN_LEFT, 0)
		l:AddChild(LM.GUI.StaticText("Mode:"), LM.GUI.ALIGN_LEFT)
		d.modePopup = LM.GUI.PopupMenu(138, true)
		local modeMenu = LM.GUI.Menu("Mode")
		modeMenu:AddItem("Text Shape", 0, MSG_MODE + 5)
		modeMenu:AddItem("Grid", 0, MSG_MODE)
		modeMenu:AddItem("Honeycomb", 0, MSG_MODE + 12)
		modeMenu:AddItem("Frame / Border", 0, MSG_MODE + 11)
		modeMenu:AddItem("Linear Row", 0, MSG_MODE + 1)
		modeMenu:AddItem("Circular", 0, MSG_MODE + 2)
		modeMenu:AddItem("Arc / Fan", 0, MSG_MODE + 10)
		modeMenu:AddItem("Spiral", 0, MSG_MODE + 6)
		modeMenu:AddItem("Wave", 0, MSG_MODE + 9)
		modeMenu:AddItem("Heart", 0, MSG_MODE + 7)
		modeMenu:AddItem("Star", 0, MSG_MODE + 8)
		modeMenu:AddItem("Random Scatter", 0, MSG_MODE + 3)
		modeMenu:AddItem("3D Scatter", 0, MSG_MODE + 4)
		modeMenu:AddItem("3D Tunnel", 0, MSG_MODE + 13)
		d.modeMenu = modeMenu
		d.modePopup:SetMenu(modeMenu)
		modeMenu:SetChecked(MSG_MODE + (initMode - 1), true)
		l:AddChild(d.modePopup, LM.GUI.ALIGN_LEFT)
		l:AddPadding(8)
		l:AddChild(LM.GUI.StaticText("Clones:"), LM.GUI.ALIGN_LEFT)
		d.countInput = LM.GUI.TextControl(50, FmtNum(C.count or 10, true), 0, LM.GUI.FIELD_UINT)
		l:AddChild(d.countInput, LM.GUI.ALIGN_LEFT)
		l:AddPadding(8)
		local okBtn, rb = pcall(function() return LM.GUI.ShortButton("↺", MSG_RESET) end)
		d.resetBtn = (okBtn and rb) or LM.GUI.Button("↺", MSG_RESET)
		pcall(function() d.resetBtn:SetToolTip("Reset all settings to defaults") end)
		l:AddChild(d.resetBtn, LM.GUI.ALIGN_LEFT)
	l:Pop()

	l:PushH(LM.GUI.ALIGN_LEFT, 0)
		l:AddChild(LM.GUI.StaticText("Text:"), LM.GUI.ALIGN_LEFT)
		l:AddPadding(4)
		d.textInput = LM.GUI.TextControl(FULL_W - 33, C.text or "MOHO", 0, LM.GUI.FIELD_TEXT)
		pcall(function() d.textInput:SetToolTip("Use / for new line (e.g. MOHO/2D)") end)
		l:AddChild(d.textInput, LM.GUI.ALIGN_LEFT)
	l:Pop()

	-- Mode parameters (3 columns)
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:PushH(LM.GUI.ALIGN_LEFT, 0)
		l:PushV(LM.GUI.ALIGN_LEFT, 0)
			d.p1Label = LM.GUI.DynamicText("Char Scale", COL_W)
			l:AddChild(d.p1Label, LM.GUI.ALIGN_LEFT)
			d.p1Input = LM.GUI.TextControl(COL_W, FmtNum(C.charScale or 0.5), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.p1Input, LM.GUI.ALIGN_LEFT)
		l:Pop()
		l:AddPadding(COL_GAP)
		l:PushV(LM.GUI.ALIGN_LEFT, 0)
			d.p2Label = LM.GUI.DynamicText("Stroke (1-2)", COL_W)
			l:AddChild(d.p2Label, LM.GUI.ALIGN_LEFT)
			d.p2Input = LM.GUI.TextControl(COL_W, FmtNum(C.textStroke or 1, true), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.p2Input, LM.GUI.ALIGN_LEFT)
		l:Pop()
		l:AddPadding(COL_GAP)
		l:PushV(LM.GUI.ALIGN_LEFT, 0)
			d.p3Label = LM.GUI.DynamicText("Letter Gap", COL_W)
			l:AddChild(d.p3Label, LM.GUI.ALIGN_LEFT)
			d.p3Input = LM.GUI.TextControl(COL_W, FmtNum(C.textGap or 1.0), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.p3Input, LM.GUI.ALIGN_LEFT)
		l:Pop()
	l:Pop()

	d.hintText = LM.GUI.DynamicText(MODE_PARAMS[initMode].hint or "", FULL_W)
	l:AddChild(d.hintText, LM.GUI.ALIGN_LEFT)

	-- Randomization ranges
	l:AddChild(LM.GUI.Divider(false), LM.GUI.ALIGN_FILL)

	l:PushH(LM.GUI.ALIGN_LEFT, 0)
		l:PushV(LM.GUI.ALIGN_LEFT, 0)
			l:AddChild(LM.GUI.DynamicText("Random", COL_W), LM.GUI.ALIGN_LEFT)
			l:AddChild(LM.GUI.DynamicText("Scale", COL_W), LM.GUI.ALIGN_LEFT)
			l:AddChild(LM.GUI.DynamicText("Rotation", COL_W), LM.GUI.ALIGN_LEFT)
			l:AddChild(LM.GUI.DynamicText("Opacity", COL_W), LM.GUI.ALIGN_LEFT)
		l:Pop()
		l:AddPadding(COL_GAP)
		l:PushV(LM.GUI.ALIGN_LEFT, 0)
			l:AddChild(LM.GUI.DynamicText("Min", COL_W), LM.GUI.ALIGN_LEFT)
			d.scaleMinInput = LM.GUI.TextControl(COL_W, FmtNum(C.scaleMin), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.scaleMinInput, LM.GUI.ALIGN_LEFT)
			d.rotMinInput = LM.GUI.TextControl(COL_W, FmtNum(C.rotMin), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.rotMinInput, LM.GUI.ALIGN_LEFT)
			d.opacMinInput = LM.GUI.TextControl(COL_W, FmtNum(C.opacMin), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.opacMinInput, LM.GUI.ALIGN_LEFT)
		l:Pop()
		l:AddPadding(COL_GAP)
		l:PushV(LM.GUI.ALIGN_LEFT, 0)
			l:AddChild(LM.GUI.DynamicText("Max", COL_W), LM.GUI.ALIGN_LEFT)
			d.scaleMaxInput = LM.GUI.TextControl(COL_W, FmtNum(C.scaleMax), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.scaleMaxInput, LM.GUI.ALIGN_LEFT)
			d.rotMaxInput = LM.GUI.TextControl(COL_W, FmtNum(C.rotMax), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.rotMaxInput, LM.GUI.ALIGN_LEFT)
			d.opacMaxInput = LM.GUI.TextControl(COL_W, FmtNum(C.opacMax), 0, LM.GUI.FIELD_FLOAT)
			l:AddChild(d.opacMaxInput, LM.GUI.ALIGN_LEFT)
		l:Pop()
	l:Pop()

	return d
end

function CZ_ClonerProDialog:ResetToDefaults()
	CZ_ClonerPro.cfg = MakeDefaultCfg()
	local C = CZ_ClonerPro.cfg

	self.selectedMode = C.mode
	self.state = CopyModeState(C)

	pcall(function()
		self.modeMenu:UncheckAll()
		self.modeMenu:SetChecked(MSG_MODE + (C.mode - 1), true)
		self.modePopup:Redraw()
	end)
	pcall(function() self.countInput:SetValue(CleanNum(C.count, true)) end)
	pcall(function() self.textInput:SetValue(C.text) end)
	pcall(function() self.scaleMinInput:SetValue(CleanNum(C.scaleMin)) end)
	pcall(function() self.scaleMaxInput:SetValue(CleanNum(C.scaleMax)) end)
	pcall(function() self.rotMinInput:SetValue(CleanNum(C.rotMin)) end)
	pcall(function() self.rotMaxInput:SetValue(CleanNum(C.rotMax)) end)
	pcall(function() self.opacMinInput:SetValue(CleanNum(C.opacMin)) end)
	pcall(function() self.opacMaxInput:SetValue(CleanNum(C.opacMax)) end)

	self:ApplyModeUI()
end

function CZ_ClonerProDialog:SaveModeInputs()
	local cfg = MODE_PARAMS[self.selectedMode or 6]
	if not cfg then return end
	local slots = {
		{ cfg.p1, self.p1Input },
		{ cfg.p2, self.p2Input },
		{ cfg.p3, self.p3Input },
	}
	for _, s in ipairs(slots) do
		local spec, inp = s[1], s[2]
		if spec and inp then
			local v = inp:FloatValue()
			if spec.isInt then v = math.floor(v + 0.5) end
			if spec.minVal and v < spec.minVal then v = spec.minVal end
			if spec.maxVal and v > spec.maxVal then v = spec.maxVal end
			self.state[spec.key] = v
		end
	end
end

function CZ_ClonerProDialog:ApplyModeUI()
	local cfg = MODE_PARAMS[self.selectedMode or 6]
	if not cfg then return end

	pcall(function() self.countInput:Enable(cfg.useCount) end)
	pcall(function() self.textInput:Enable(cfg.useText) end)

	local slots = {
		{ cfg.p1, self.p1Label, self.p1Input },
		{ cfg.p2, self.p2Label, self.p2Input },
		{ cfg.p3, self.p3Label, self.p3Input },
	}
	for _, s in ipairs(slots) do
		local spec, lbl, inp = s[1], s[2], s[3]
		if spec then
			pcall(function() lbl:SetValue(spec.label); lbl:Redraw() end)
			local val = self.state[spec.key]
			if spec.minVal and val and val < spec.minVal then val = spec.minVal end
			if spec.maxVal and val and val > spec.maxVal then val = spec.maxVal end
			pcall(function() inp:SetValue(CleanNum(val, spec.isInt)) end)
			pcall(function() inp:Enable(true) end)
		else
			pcall(function() lbl:SetValue(""); lbl:Redraw() end)
			pcall(function() inp:SetValue("") end)
			pcall(function() inp:Enable(false) end)
		end
	end

	pcall(function() self.hintText:SetValue(cfg.hint or ""); self.hintText:Redraw() end)
end

function CZ_ClonerProDialog:UpdateWidgets()
	self:ApplyModeUI()
end

function CZ_ClonerProDialog:OnOK()
	self:SaveModeInputs()
	local C = CZ_ClonerPro.cfg
	C.mode        = self.selectedMode or 6
	C.count       = math.max(1, self.countInput:IntValue())
	C.text        = self.textInput:Value() or "MOHO"
	for k, v in pairs(self.state) do C[k] = v end
	C.scaleMin    = self.scaleMinInput:FloatValue()
	C.scaleMax    = self.scaleMaxInput:FloatValue()
	C.rotMin      = self.rotMinInput:FloatValue()
	C.rotMax      = self.rotMaxInput:FloatValue()
	C.opacMin     = self.opacMinInput:FloatValue()
	C.opacMax     = self.opacMaxInput:FloatValue()
end

function CZ_ClonerProDialog:HandleMessage(msg)
	-- Handle mode popup selection
	if msg >= MSG_MODE and msg <= MSG_MODE + (NUM_MODES - 1) then
		self:SaveModeInputs()
		self.selectedMode = msg - MSG_MODE + 1
		self:ApplyModeUI()
	elseif msg == MSG_RESET then
		self:ResetToDefaults()
	end
end

-- ============================================================
-- Helpers: Smart Group Naming & Balanced Multi-Source Picker
-- ============================================================

local MODE_GROUP_TAGS = {
	[1]  = "Grid",
	[2]  = "Linear",
	[3]  = "Circular",
	[4]  = "Scatter",
	[5]  = "3DScatter",
	[6]  = "Text",
	[7]  = "Spiral",
	[8]  = "Heart",
	[9]  = "Star",
	[10] = "Wave",
	[11] = "Arc",
	[12] = "Frame",
	[13] = "Honeycomb",
	[14] = "Tunnel3D",
}

local function Utf8Truncate(str, maxChars)
	local out = {}
	local i, len, count = 1, #str, 0
	while i <= len and count < maxChars do
		local b = string.byte(str, i)
		local n = 1
		if b >= 240 then n = 4
		elseif b >= 224 then n = 3
		elseif b >= 192 then n = 2 end
		table.insert(out, string.sub(str, i, math.min(len, i + n - 1)))
		i = i + n
		count = count + 1
	end
	return table.concat(out)
end

local function MakeGroupName(primaryName, modeIdx, textStr, sourceCount)
	local base = (sourceCount > 1) and (primaryName .. "_Multi") or primaryName
	if modeIdx == 6 then
		local clean = (textStr or ""):gsub("\\/", " ")
		clean = clean:gsub("[/|%c]+", "_")
		clean = clean:gsub("%s+", "_")
		clean = clean:gsub("_+", "_")
		clean = clean:gsub("^_+", ""):gsub("_+$", "")
		clean = Utf8Truncate(clean, 18)
		clean = clean:gsub("_+$", "")
		if clean == "" then clean = "Text" end
		return base .. "_" .. clean
	end
	local tag = MODE_GROUP_TAGS[modeIdx] or "clones"
	return base .. "_" .. tag
end

local function MakeBalancedPicker(nSources)
	local bag = {}
	local bagIdx = 0
	local lastPick = 0
	return function()
		if nSources <= 1 then return 1 end
		if bagIdx == 0 or bagIdx > #bag then
			bag = {}
			for k = 1, nSources do bag[k] = k end
			for k = nSources, 2, -1 do
				local j = math.random(1, k)
				bag[k], bag[j] = bag[j], bag[k]
			end
			-- Avoid back-to-back repeat across bag boundary
			if bag[1] == lastPick and nSources >= 2 then
				local swapIdx = math.random(2, nSources)
				bag[1], bag[swapIdx] = bag[swapIdx], bag[1]
			end
			bagIdx = 1
		end
		local pick = bag[bagIdx]
		bagIdx = bagIdx + 1
		lastPick = pick
		return pick
	end
end

-- ============================================================
-- Main Run Function
-- ============================================================

function CZ_ClonerPro:Run(moho)
	local doc = moho.document
	if doc == nil then return end

	-- Collect all selected layers (supports Multi-Source cloning)
	local sourceLayers = {}
	local seenLayers = {}
	pcall(function()
		local selCount = doc:CountSelectedLayers()
		for i = 0, selCount - 1 do
			local lyr = doc:GetSelectedLayer(i)
			if lyr ~= nil and not seenLayers[lyr] then
				seenLayers[lyr] = true
				table.insert(sourceLayers, lyr)
			end
		end
	end)
	if #sourceLayers == 0 and moho.layer ~= nil then
		table.insert(sourceLayers, moho.layer)
	end
	if #sourceLayers == 0 then
		print("[CZ_ClonerPro] No layer selected.")
		return
	end

	local primarySource = moho.layer or sourceLayers[1]

	math.randomseed(os.time())

	-- Show dialog
	local dlog = CZ_ClonerProDialog:new(moho, #sourceLayers)
	if dlog:DoModal() == LM.GUI.MSG_CANCEL then
		return
	end

	-- Read values from dialog state (saved on OK)
	local S = dlog.state or {}
	local cloneCount = dlog.countInput:IntValue()
	if cloneCount < 1 then cloneCount = 10 end
	local modeIdx = dlog.selectedMode or 6
	local cols = math.floor((S.cols or 5) + 0.5)
	if cols < 1 then cols = 5 end
	local spacingX = S.spacingX or 1.5
	local spacingY = S.spacingY or 1.5
	local linearAngle = S.linearAngle or 0
	local linearLines = math.max(1, math.min(2, math.floor((S.linearLines or 1) + 0.5)))
	local radius = S.radius or 3.0
	if radius <= 0 then radius = 3.0 end
	local circStart = S.circStart or 0
	local circRings = math.max(1, math.min(2, math.floor((S.circRings or 1) + 0.5)))
	local rangeX = S.rangeX or 5.0
	if rangeX <= 0 then rangeX = 5.0 end
	local rangeY = S.rangeY or 5.0
	if rangeY <= 0 then rangeY = 5.0 end
	local rangeZ = S.rangeZ or 3.0
	if rangeZ <= 0 then rangeZ = 3.0 end

	local spiralTurns = S.spiralTurns or 3.0
	local spiralOuter = S.spiralOuter or 4.0
	local spiralInner = S.spiralInner or 0.3
	local heartSize   = S.heartSize or 3.0
	local heartStroke = math.max(1, math.min(2, math.floor((S.heartStroke or 1) + 0.5)))
	local heartAngle  = S.heartAngle or 0.0
	local starSize    = S.starSize or 3.0
	local starPoints  = math.max(3, math.min(12, math.floor((S.starPoints or 5) + 0.5)))
	local starInner   = S.starInner or 0.45
	local waveLen      = S.waveLen or 8.0
	local waveAmp      = S.waveAmp or 1.5
	local waveCycles   = S.waveCycles or 2.0
	local arcRadius    = S.arcRadius or 3.0
	local arcAngle     = S.arcAngle or 180.0
	local arcStart     = S.arcStart or 0.0
	local frameW       = S.frameW or 6.0
	local frameH       = S.frameH or 4.0
	local frameStroke  = math.max(1, math.min(2, math.floor((S.frameStroke or 1) + 0.5)))
	local hexCols      = math.max(1, math.floor((S.hexCols or 5) + 0.5))
	local hexSpaceX    = S.hexSpaceX or 1.5
	local hexSpaceY    = S.hexSpaceY or 1.3
	local tunnelZ      = S.tunnelZ or 1.0
	local tunnelTwist  = S.tunnelTwist or 15.0
	local tunnelSpread = S.tunnelSpread or 0.0

	local scaleMin = dlog.scaleMinInput:FloatValue()
	local scaleMax = dlog.scaleMaxInput:FloatValue()
	if scaleMin > scaleMax then scaleMin, scaleMax = scaleMax, scaleMin end
	local doRandScale = (math.abs(scaleMin - 1.0) > 1e-4 or math.abs(scaleMax - 1.0) > 1e-4)
	local rotMin = dlog.rotMinInput:FloatValue()
	local rotMax = dlog.rotMaxInput:FloatValue()
	if rotMin > rotMax then rotMin, rotMax = rotMax, rotMin end
	local doRandRot = (math.abs(rotMin) > 1e-4 or math.abs(rotMax) > 1e-4)
	local opacMin = dlog.opacMinInput:FloatValue()
	local opacMax = dlog.opacMaxInput:FloatValue()
	if opacMin > opacMax then opacMin, opacMax = opacMax, opacMin end
	local doRandOpacity = (math.abs(opacMin - 1.0) > 1e-4 or math.abs(opacMax - 1.0) > 1e-4)
	local doGroup = true       -- Always group clones into a new Group Layer
	local doHideSource = true  -- Always hide source template layer(s) after cloning
	local textStr = dlog.textInput:Value() or "MOHO"
	local charScale = S.charScale or 0.5
	if charScale <= 0 then charScale = 0.5 end
	local textStroke = math.max(1, math.min(2, math.floor((S.textStroke or 1) + 0.5)))
	local textGap = S.textGap
	if textGap == nil or textGap < 0 then textGap = 1.0 end

	if cloneCount < 1 then
		print("[CZ_ClonerPro] Clone count must be at least 1.")
		return
	end
	if spacingX == 0 then spacingX = 0.1 end
	if spacingY == 0 then spacingY = 0.1 end

	-- Calculate positions
	local positions = {}
	if modeIdx == 1 then
		positions = ArrangeGrid(cloneCount, cols, spacingX, spacingY)
	elseif modeIdx == 2 then
		positions = ArrangeLinear(cloneCount, spacingX, linearAngle, linearLines)
	elseif modeIdx == 3 then
		positions = ArrangeCircular(cloneCount, radius, circStart, circRings)
	elseif modeIdx == 4 then
		positions = ArrangeRandom(cloneCount, rangeX, rangeY)
	elseif modeIdx == 5 then
		positions = ArrangeRandom3D(cloneCount, rangeX, rangeY, rangeZ)
	elseif modeIdx == 6 then
		positions = ArrangeText(textStr, charScale, textGap, textStroke)
	elseif modeIdx == 7 then
		positions = ArrangeSpiral(cloneCount, spiralTurns, spiralOuter, spiralInner)
	elseif modeIdx == 8 then
		positions = ArrangeHeart(cloneCount, heartSize, heartStroke, heartAngle)
	elseif modeIdx == 9 then
		positions = ArrangeStar(cloneCount, starSize, starPoints, starInner)
	elseif modeIdx == 10 then
		positions = ArrangeWave(cloneCount, waveLen, waveAmp, waveCycles)
	elseif modeIdx == 11 then
		positions = ArrangeArc(cloneCount, arcRadius, arcAngle, arcStart)
	elseif modeIdx == 12 then
		positions = ArrangeFrame(cloneCount, frameW, frameH, frameStroke)
	elseif modeIdx == 13 then
		positions = ArrangeHoneycomb(cloneCount, hexCols, hexSpaceX, hexSpaceY)
	elseif modeIdx == 14 then
		positions = ArrangeTunnel3D(cloneCount, tunnelZ, tunnelTwist, tunnelSpread)
	end

	cloneCount = #positions
	if cloneCount < 1 then
		print("[CZ_ClonerPro] No clone positions generated.")
		return
	end

	-- Prepare undo
	moho.document:PrepUndo(nil)
	moho.document:SetDirty()

	local frame = moho.frame
	local parentGroup = primarySource:Parent()

	-- Read primary source's translation (all clones center around primarySource)
	local baseX, baseY, baseZ = 0, 0, 0
	pcall(function()
		local sv = primarySource.fTranslation:GetValue(frame)
		if sv then baseX, baseY, baseZ = sv.x, sv.y, sv.z end
	end)

	-- Cache each source layer's scale, rotation, and name before duplicating
	local sourceMeta = {}
	for idx, src in ipairs(sourceLayers) do
		local m = { layer = src, name = src:Name(), sx = 1, sy = 1, sz = 1, rotZ = 0 }
		pcall(function()
			local sc = src.fScale:GetValue(frame)
			if sc then m.sx, m.sy, m.sz = sc.x, sc.y, sc.z end
		end)
		pcall(function()
			m.rotZ = src.fRotationZ:GetValue(frame) or 0
		end)
		sourceMeta[idx] = m
	end

	local groupName = MakeGroupName(primarySource:Name(), modeIdx, textStr, #sourceLayers)

	local function CreateClonesGroup()
		local g = moho:CreateNewLayer(MOHO.LT_GROUP, false)
		if g ~= nil then
			g:SetName(groupName)
			if parentGroup ~= nil then
				pcall(function() moho:PlaceLayerInGroup(g, parentGroup, true, false) end)
			elseif g:Parent() ~= nil then
				pcall(function() moho:PlaceLayerBehindAnother(g, primarySource) end)
			end
		end
		return g
	end

	-- Duplicate layers
	local clones = {}
	local pickSource = MakeBalancedPicker(#sourceMeta)

	for i = 1, cloneCount do
		local pos = positions[i] or {x = 0, y = 0, z = 0}
		local srcInfo = sourceMeta[pickSource()]

		-- Randomized values
		local scaleVal = 1.0
		if doRandScale then scaleVal = RandomFloat(scaleMin, scaleMax) end
		local rotVal = 0
		if doRandRot then rotVal = RandomFloat(rotMin, rotMax) end
		local opacVal = 1.0
		if doRandOpacity then opacVal = math.max(0, math.min(1, RandomFloat(opacMin, opacMax))) end

		-- Duplicate selected source layer (works for Vector, Image, Bone, Group, Switch, etc.)
		local newLayer = moho:DuplicateLayer(srcInfo.layer)

		if newLayer ~= nil then
			pcall(function() newLayer:SetVisible(true) end)
			newLayer:SetName(srcInfo.name .. "_clone_" .. string.format("%03d", i))

			-- Set translation relative to primary source's position
			pcall(function()
				local transVec = LM.Vector3:new_local()
				transVec.x = baseX + pos.x
				transVec.y = baseY + pos.y
				transVec.z = baseZ + (pos.z or 0)
				newLayer.fTranslation:SetValue(frame, transVec)
			end)

			-- Set scale relative to this source layer's scale
			if doRandScale and scaleVal ~= 1.0 then
				pcall(function()
					local scaleVec = LM.Vector3:new_local()
					scaleVec.x = srcInfo.sx * scaleVal
					scaleVec.y = srcInfo.sy * scaleVal
					scaleVec.z = srcInfo.sz
					newLayer.fScale:SetValue(frame, scaleVec)
				end)
			end

			-- Set rotation relative to this source layer's rotation (mode Twist + Random)
			local totalRotDeg = (pos.rotZ or 0) + (doRandRot and rotVal or 0)
			if math.abs(totalRotDeg) > 1e-6 then
				pcall(function()
					newLayer.fRotationZ:SetValue(frame, srcInfo.rotZ + math.rad(totalRotDeg))
				end)
			end

			-- Set opacity
			if doRandOpacity then
				pcall(function()
					newLayer.fAlpha:SetValue(frame, opacVal)
				end)
			end

			table.insert(clones, newLayer)
		end
	end

	-- Group clones after duplicating
	local groupLayer = nil
	if doGroup and #clones > 0 then
		groupLayer = CreateClonesGroup()
		if groupLayer ~= nil then
			for i = #clones, 1, -1 do
				pcall(function()
					moho:PlaceLayerInGroup(clones[i], groupLayer, true, true)
				end)
			end
		end
	end

	-- Hide source layers after duplicating
	if doHideSource then
		for _, src in ipairs(sourceLayers) do
			pcall(function() src:SetVisible(false) end)
		end
	end

	-- Select group, first clone, or primary source
	if groupLayer ~= nil then
		moho:SetSelLayer(groupLayer)
	elseif #clones > 0 and doHideSource then
		moho:SetSelLayer(clones[1])
	else
		moho:SetSelLayer(primarySource)
	end

	moho:UpdateUI()
end

-- ============================================================
-- Prefs
-- ============================================================

function CZ_ClonerPro:LoadPrefs(prefs)
	pcall(function()
		local C = self.cfg
		local P = "CZ_ClonerPro."
		C.mode         = prefs:GetInt(P .. "mode", C.mode)
		if C.mode < 1 or C.mode > NUM_MODES then C.mode = 6 end
		C.count        = prefs:GetInt(P .. "count", C.count)
		C.cols         = prefs:GetInt(P .. "cols", C.cols)
		C.spacingX     = prefs:GetFloat(P .. "spacingX", C.spacingX)
		C.spacingY     = prefs:GetFloat(P .. "spacingY", C.spacingY)
		C.linearAngle  = prefs:GetFloat(P .. "linearAngle", C.linearAngle)
		C.linearLines  = math.max(1, math.min(2, prefs:GetInt(P .. "linearLines", C.linearLines)))
		C.radius       = prefs:GetFloat(P .. "radius", C.radius)
		C.circStart    = prefs:GetFloat(P .. "circStart", C.circStart)
		C.circRings    = math.max(1, math.min(2, prefs:GetInt(P .. "circRings", C.circRings)))
		C.rangeX       = prefs:GetFloat(P .. "rangeX", C.rangeX)
		C.rangeY       = prefs:GetFloat(P .. "rangeY", C.rangeY)
		C.rangeZ       = prefs:GetFloat(P .. "rangeZ", C.rangeZ)
		C.text         = prefs:GetString(P .. "text", C.text)
		C.charScale    = prefs:GetFloat(P .. "charScale", C.charScale)
		if C.charScale <= 0 then C.charScale = 0.5 end
		C.textStroke   = math.max(1, math.min(2, prefs:GetInt(P .. "textStroke", C.textStroke)))
		C.textGap      = math.max(0.0, prefs:GetFloat(P .. "textGap", C.textGap))
		C.spiralTurns  = math.max(0.25, prefs:GetFloat(P .. "spiralTurns", C.spiralTurns))
		C.spiralOuter  = math.max(0.1, prefs:GetFloat(P .. "spiralOuter", C.spiralOuter))
		C.spiralInner  = math.max(0.0, prefs:GetFloat(P .. "spiralInner", C.spiralInner))
		C.heartSize    = math.max(0.1, prefs:GetFloat(P .. "heartSize", C.heartSize))
		C.heartStroke  = math.max(1, math.min(2, prefs:GetInt(P .. "heartStroke", C.heartStroke)))
		C.heartAngle   = prefs:GetFloat(P .. "heartAngle", C.heartAngle)
		C.starSize     = math.max(0.1, prefs:GetFloat(P .. "starSize", C.starSize))
		C.starPoints   = math.max(3, math.min(12, prefs:GetInt(P .. "starPoints", C.starPoints)))
		C.starInner    = math.max(0.15, math.min(0.9, prefs:GetFloat(P .. "starInner", C.starInner)))
		C.waveLen      = math.max(0.5, prefs:GetFloat(P .. "waveLen", C.waveLen))
		C.waveAmp      = math.max(0.0, prefs:GetFloat(P .. "waveAmp", C.waveAmp))
		C.waveCycles   = math.max(0.25, prefs:GetFloat(P .. "waveCycles", C.waveCycles))
		C.arcRadius    = math.max(0.1, prefs:GetFloat(P .. "arcRadius", C.arcRadius))
		C.arcAngle     = prefs:GetFloat(P .. "arcAngle", C.arcAngle)
		C.arcStart     = prefs:GetFloat(P .. "arcStart", C.arcStart)
		C.frameW       = math.max(0.2, prefs:GetFloat(P .. "frameW", C.frameW))
		C.frameH       = math.max(0.2, prefs:GetFloat(P .. "frameH", C.frameH))
		C.frameStroke  = math.max(1, math.min(2, prefs:GetInt(P .. "frameStroke", C.frameStroke)))
		C.hexCols      = math.max(1, prefs:GetInt(P .. "hexCols", C.hexCols))
		C.hexSpaceX    = math.max(0.05, prefs:GetFloat(P .. "hexSpaceX", C.hexSpaceX))
		C.hexSpaceY    = math.max(0.05, prefs:GetFloat(P .. "hexSpaceY", C.hexSpaceY))
		C.tunnelZ      = prefs:GetFloat(P .. "tunnelZ", C.tunnelZ)
		C.tunnelTwist  = prefs:GetFloat(P .. "tunnelTwist", C.tunnelTwist)
		C.tunnelSpread = math.max(0.0, prefs:GetFloat(P .. "tunnelSpread", C.tunnelSpread))
		C.scaleMin     = prefs:GetFloat(P .. "scaleMin", C.scaleMin)
		C.scaleMax     = prefs:GetFloat(P .. "scaleMax", C.scaleMax)
		C.rotMin       = prefs:GetFloat(P .. "rotMin", C.rotMin)
		C.rotMax       = prefs:GetFloat(P .. "rotMax", C.rotMax)
		C.opacMin      = prefs:GetFloat(P .. "opacMin", C.opacMin)
		C.opacMax      = prefs:GetFloat(P .. "opacMax", C.opacMax)
	end)
end

function CZ_ClonerPro:SavePrefs(prefs)
	pcall(function()
		local C = self.cfg
		local P = "CZ_ClonerPro."
		prefs:SetInt(P .. "mode", C.mode)
		prefs:SetInt(P .. "count", C.count)
		prefs:SetInt(P .. "cols", C.cols)
		prefs:SetFloat(P .. "spacingX", C.spacingX)
		prefs:SetFloat(P .. "spacingY", C.spacingY)
		prefs:SetFloat(P .. "linearAngle", C.linearAngle)
		prefs:SetInt(P .. "linearLines", C.linearLines)
		prefs:SetFloat(P .. "radius", C.radius)
		prefs:SetFloat(P .. "circStart", C.circStart)
		prefs:SetInt(P .. "circRings", C.circRings)
		prefs:SetFloat(P .. "rangeX", C.rangeX)
		prefs:SetFloat(P .. "rangeY", C.rangeY)
		prefs:SetFloat(P .. "rangeZ", C.rangeZ)
		prefs:SetString(P .. "text", C.text)
		prefs:SetFloat(P .. "charScale", C.charScale)
		prefs:SetInt(P .. "textStroke", C.textStroke)
		prefs:SetFloat(P .. "textGap", C.textGap)
		prefs:SetFloat(P .. "spiralTurns", C.spiralTurns)
		prefs:SetFloat(P .. "spiralOuter", C.spiralOuter)
		prefs:SetFloat(P .. "spiralInner", C.spiralInner)
		prefs:SetFloat(P .. "heartSize", C.heartSize)
		prefs:SetInt(P .. "heartStroke", C.heartStroke)
		prefs:SetFloat(P .. "heartAngle", C.heartAngle)
		prefs:SetFloat(P .. "starSize", C.starSize)
		prefs:SetInt(P .. "starPoints", C.starPoints)
		prefs:SetFloat(P .. "starInner", C.starInner)
		prefs:SetFloat(P .. "waveLen", C.waveLen)
		prefs:SetFloat(P .. "waveAmp", C.waveAmp)
		prefs:SetFloat(P .. "waveCycles", C.waveCycles)
		prefs:SetFloat(P .. "arcRadius", C.arcRadius)
		prefs:SetFloat(P .. "arcAngle", C.arcAngle)
		prefs:SetFloat(P .. "arcStart", C.arcStart)
		prefs:SetFloat(P .. "frameW", C.frameW)
		prefs:SetFloat(P .. "frameH", C.frameH)
		prefs:SetInt(P .. "frameStroke", C.frameStroke)
		prefs:SetInt(P .. "hexCols", C.hexCols)
		prefs:SetFloat(P .. "hexSpaceX", C.hexSpaceX)
		prefs:SetFloat(P .. "hexSpaceY", C.hexSpaceY)
		prefs:SetFloat(P .. "tunnelZ", C.tunnelZ)
		prefs:SetFloat(P .. "tunnelTwist", C.tunnelTwist)
		prefs:SetFloat(P .. "tunnelSpread", C.tunnelSpread)
		prefs:SetFloat(P .. "scaleMin", C.scaleMin)
		prefs:SetFloat(P .. "scaleMax", C.scaleMax)
		prefs:SetFloat(P .. "rotMin", C.rotMin)
		prefs:SetFloat(P .. "rotMax", C.rotMax)
		prefs:SetFloat(P .. "opacMin", C.opacMin)
		prefs:SetFloat(P .. "opacMax", C.opacMax)
	end)
end

function CZ_ClonerPro:ResetPrefs()
	self.cfg = MakeDefaultCfg()
end
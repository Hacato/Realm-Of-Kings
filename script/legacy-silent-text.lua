-- Scoped literal-text catalog for restored Silent support; not a general engine API.
-- Generated from official and authorized source card text, not current name imitation.
SilentArchiveText=SilentArchiveText or {}
local s=SilentArchiveText
local monster={
 [1995985]=true, -- Silent Swordsman LV3
 [15180041]=true, -- Silent Swordsman
 [19502505]=true, -- Silent Paladin
 [37267041]=true, -- Silent Swordsman LV7
 [39321065]=true, -- Silent Swordsman Zero
 [41175645]=true, -- Silent Magician
 [65726770]=true, -- Silent Magician Zero
 [72443568]=true, -- Silent Magician LV8
 [72443569]=true, -- Silent Magician LV8
 [73665146]=true, -- Silent Magician LV4
 [74388798]=true, -- Silent Swordsman LV5
 [210924001]=true, -- Baby Gandora
 [210924002]=true, -- Silent Golem
 [210924003]=true, -- Silent Knight
 [210924004]=true, -- Silent Mage
 [210924005]=true, -- Silent Ninja
}
local spell={
 [18563744]=true, -- Silent Sword Slash
 [44968459]=true, -- Silent Burning
 [210924006]=true, -- Silent Start
 [210924007]=true, -- Silent Devotion
 [210924008]=true, -- Silent Strike
 [210924009]=true, -- Silent Spell
 [210924010]=true, -- Boundless Gigarays
 [210924011]=true, -- Silent Ceremony
}
function s.Monster(c)
 return c:IsMonster() and (monster[c:GetOriginalCode()] or monster[c:GetOriginalCodeRule()])==true
end
function s.Spell(c)
 return c:IsSpell() and (spell[c:GetOriginalCode()] or spell[c:GetOriginalCodeRule()])==true
end
function s.Archetype(c) return c:IsSetCard(0xe7) or c:IsSetCard(0xe8) end

-- YuYuYu - Mankai Awaken
-- scripted by AsahiRei; compatibility correction by Maren Vale
Duel.LoadScript("yuyuyu-utility.lua")
local s,id=GetID()
s.listed_series={0x902}
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetDescription(1171)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetTarget(s.target)
    e:SetOperation(s.activate)
    c:RegisterEffect(e)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return YuYuYu.RitualCheck(e,tp,12,LOCATION_HAND|LOCATION_DECK) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK)
end
function s.activate(e,tp)
    YuYuYu.RitualOperation(e,tp,12,LOCATION_HAND|LOCATION_DECK)
    local f=Effect.CreateEffect(e:GetHandler())
    f:SetType(EFFECT_TYPE_FIELD)
    f:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    f:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
    f:SetTargetRange(1,0)
    f:SetTarget(function(_,c) return not c:IsType(TYPE_RITUAL) end)
    f:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(f,tp)
end

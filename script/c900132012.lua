-- YuYuYu - Hero Transformation
-- scripted by AsahiRei; compatibility correction by Maren Vale
Duel.LoadScript("yuyuyu-utility.lua")
local s,id=GetID()
local SET=0x902
local TOKEN=900132101
s.listed_series={SET}
s.listed_names={TOKEN}
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetTarget(s.target)
    e:SetOperation(s.activate)
    c:RegisterEffect(e)
end
function s.tokencount(e,tp)
    if not Duel.IsPlayerCanSpecialSummonMonster(tp,TOKEN,SET,TYPES_TOKEN,0,0,3,RACE_FAIRY,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE) then return 0 end
    local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
    if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft=math.min(ft,1) end
    return math.max(ft,0)
end
function s.ritfilter(c,e,tp)
    return YuYuYu.RitualFilter(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_RITUAL,tp,false,true)
end
function s.materialcheck(c,e,tp,ft)
    -- Check prospectively using available cards plus the Level 3 Tokens.
    local mg=Duel.GetRitualMaterial(tp):Filter(function(mc)
        return mc~=c and mc:IsControler(tp) and mc:IsLocation(LOCATION_HAND|LOCATION_MZONE)
            and mc:IsCanBeRitualMaterial(c)
    end,nil)
    for k=0,math.min(ft,2) do
        local need=6-3*k
        if need==0 then return true end
        if #mg>0 then
            local ok=aux.SelectUnselectGroup(mg,e,tp,1,6,function(sg)
                return sg:GetSum(Card.GetLevel)==need and (k>0 or sg:IsExists(Card.IsLocation,1,nil,LOCATION_MZONE) or Duel.GetLocationCount(tp,LOCATION_MZONE)>ft or (c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0))
            end,0)
            if ok then return true end
        end
    end
    return false
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    local ft=s.tokencount(e,tp)
    if chk==0 then
        return ft>0 and Duel.IsExistingMatchingCard(function(c)
            return s.ritfilter(c,e,tp) and s.materialcheck(c,e,tp,ft)
        end,tp,LOCATION_HAND|LOCATION_EXTRA,0,1,nil)
    end
    Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,ft,tp,0)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,ft,tp,0)
end
function s.activate(e,tp)
    local c=e:GetHandler()
    local ft=s.tokencount(e,tp)
    if ft<=0 then return end
    local g=Group.CreateGroup()
    for i=1,ft do
        local tc=Duel.CreateToken(tp,TOKEN)
        if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
            g:AddCard(tc)
            tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1)
        end
    end
    Duel.SpecialSummonComplete()
    if #g==0 then return end
    local ge=Effect.CreateEffect(c)
    ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
    ge:SetCode(EVENT_PHASE|PHASE_END)
    ge:SetCountLimit(1)
    ge:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
    ge:SetOperation(function(e,tp)
        local dg=Duel.GetMatchingGroup(function(tc) return tc:IsCode(TOKEN) and tc:GetFlagEffect(id)>0 end,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
        if #dg>0 then Duel.Destroy(dg,REASON_EFFECT) end
    end)
    ge:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(ge,tp)
    local le=Effect.CreateEffect(c)
    le:SetType(EFFECT_TYPE_FIELD)
    le:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_OATH)
    le:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    le:SetTargetRange(1,0)
    le:SetTarget(function(_,tc) return tc:IsLocation(LOCATION_EXTRA) and not (tc:IsType(TYPE_PENDULUM) and tc:IsFaceup()) end)
    le:SetReset(RESET_PHASE|PHASE_END)
    Duel.RegisterEffect(le,tp)
    if not YuYuYu.RitualCheck(e,tp,6,LOCATION_HAND|LOCATION_EXTRA) then return end
    Duel.BreakEffect()
    local success=YuYuYu.RitualOperation(e,tp,6,LOCATION_HAND|LOCATION_EXTRA)
    if success and YuYuYu.RitualCheck(e,tp,6,LOCATION_HAND|LOCATION_EXTRA) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.BreakEffect()
        YuYuYu.RitualOperation(e,tp,6,LOCATION_HAND|LOCATION_EXTRA)
    end
end

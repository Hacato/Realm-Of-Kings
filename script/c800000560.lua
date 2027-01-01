--SZS X-Drive Maria
--Original card/script by AsahiRei; independent CCS-branch adaptation by Maren Vale
local s,id=GetID()
local SET=0x2406
function s.initial_effect(c)
    c:EnableReviveLimit()
    --Exactly one Tuner (or a Level 4 SZS substitute) and one SZS non-Tuner.
    Synchro.AddProcedure(c,nil,1,1,s.non_tuner,1,1,s.sub_tuner)
    --Track individual Special Summoned monsters for each player throughout the turn.
    if not s.global_check then
        s.global_check=true
        local ge=Effect.GlobalEffect()
        ge:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge:SetCode(EVENT_SPSUMMON_SUCCESS)
        ge:SetOperation(s.count_summons)
        Duel.RegisterEffect(ge,0)
    end
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
    e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e1:SetRange(LOCATION_MZONE)
    e1:SetTargetRange(0,1)
    e1:SetCondition(s.opp_turn)
    e1:SetTarget(function(e,c,tp) return s.remaining(e,tp)<=0 end)
    c:RegisterEffect(e1)
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_LEFT_SPSUMMON_COUNT)
    e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTargetRange(0,1)
    e2:SetCondition(s.opp_turn)
    e2:SetValue(function(e,re,tp) return s.remaining(e,tp) end)
    c:RegisterEffect(e2)
    --Compatibility with legacy group-summon scripts that recognize Spirit Dragon.
    local ec=Effect.CreateEffect(c)
    ec:SetType(EFFECT_TYPE_FIELD)
    ec:SetCode(CARD_BLUEEYES_SPIRIT)
    ec:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    ec:SetRange(LOCATION_MZONE)
    ec:SetTargetRange(0,1)
    ec:SetCondition(function(e)
        return s.opp_turn(e) and s.remaining(e,1-e:GetHandlerPlayer())==1
    end)
    c:RegisterEffect(ec)
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,0))
    e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
    e3:SetCode(EVENT_PHASE|PHASE_END)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCountLimit(1)
    e3:SetOperation(s.maintenance)
    c:RegisterEffect(e3)
end
s.listed_series={SET}
function s.non_tuner(c,sc,sumtype,tp)
    return c:IsNotTuner(sc,tp) and c:IsSetCard(SET,sc,sumtype,tp)
end
function s.sub_tuner(c,sc,sumtype,tp)
    return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup()
        and c:IsLevel(4) and c:IsSetCard(SET,sc,sumtype,tp)
end
function s.count_summons(e,tp,eg)
    for tc in aux.Next(eg) do
        local p=tc:GetSummonPlayer()
        if p==0 or p==1 then Duel.RegisterFlagEffect(p,id,RESET_PHASE|PHASE_END,0,1) end
    end
end
function s.opp_turn(e)
    return Duel.GetTurnPlayer()~=e:GetHandlerPlayer()
end
function s.support(c)
    return c:IsFaceup() and c:IsSetCard(SET) and c:IsType(TYPE_XYZ|TYPE_SYNCHRO)
end
function s.remaining(e,tp)
    local c=e:GetHandler()
    local cap=Duel.GetMatchingGroupCount(s.support,c:GetControler(),LOCATION_MZONE,0,c)
    return math.max(0,cap-Duel.GetFlagEffect(tp,id))
end
function s.maintenance(e,tp)
    local c=e:GetHandler()
    if Duel.CheckLPCost(tp,1000) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.PayLPCost(tp,1000)
    else
        Duel.Destroy(c,REASON_EFFECT)
    end
end

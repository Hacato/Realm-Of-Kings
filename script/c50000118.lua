-- The Weirdo: Waluirdo !
local s,id=GetID()
local SET_WALUI=0x704
s.listed_series={SET_WALUI}
function s.initial_effect(c)
    --Special Summon from hand when only the opponent controls a monster.
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetRange(LOCATION_HAND)
    e1:SetCondition(s.spcon)
    c:RegisterEffect(e1)
    --Banish this card and another Walui monster from your GY to Fusion Summon during either Main Phase.
    local e2=Fusion.CreateSummonEff({handler=c,fusfilter=function(fc) return fc:IsSetCard(SET_WALUI) end,desc=aux.Stringid(id,0)})
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetRange(LOCATION_GRAVE)
    e2:SetCondition(function() return Duel.IsMainPhase() end)
    e2:SetCost(s.fuscost)
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON|CATEGORY_REMOVE)
    c:RegisterEffect(e2)
end
function s.spcon(e,c)
    if not c then return true end
    local tp=c:GetControler()
    return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
        and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
        and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
function s.rmfilter(c)
    return c:IsMonster() and c:IsSetCard(SET_WALUI) and c:IsAbleToRemoveAsCost()
end
function s.fuscost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:IsAbleToRemoveAsCost() and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_GRAVE,0,1,c) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_GRAVE,0,1,1,c)
    g:AddCard(c)
    Duel.Remove(g,POS_FACEUP,REASON_COST)
end

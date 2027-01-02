-- Scoped activation helper for the stock Madolche Chateau.
-- Native ActivateFieldSpell performs placement, cost and activation event,
-- but does not execute the stock Field Spell's activation operation.
MadolcheChateau=MadolcheChateau or {}
local M=MadolcheChateau
local EVENT_CHATEAU=EVENT_CUSTOM+14001430
function M.Activate(c,e,tp,eg,ep,ev,re,r,rp)
    if not c or not c:IsCode(14001430) then return false end
    if not Duel.ActivateFieldSpell(c,e,tp,eg,ep,ev,re,r,rp) then return false end
    local ce=Effect.CreateEffect(c)
    ce:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
    ce:SetCode(EVENT_CHATEAU)
    ce:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    ce:SetRange(LOCATION_FZONE)
    ce:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_CHAIN)
    ce:SetCountLimit(1)
    ce:SetOperation(M.Resolve)
    c:RegisterEffect(ce)
    Duel.RaiseSingleEvent(c,EVENT_CHATEAU,e,REASON_EFFECT,tp,tp,0)
    return true
end
function M.Resolve(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsFaceup() or not c:IsLocation(LOCATION_FZONE) then return end
    local te=c:GetActivateEffect()
    local op=te and te:GetOperation()
    if not op then return end
    c:CreateEffectRelation(te)
    op(te,tp,eg,ep,ev,re,r,rp)
    c:ReleaseEffectRelation(te)
    e:Reset()
end

--Nickit - Yell
local s,id=GetID()
function s.initial_effect(c)
    --Normal Summon
    local e1=Effect.CreateEffect(c)
    e1:SetCategory(CATEGORY_SUMMON)
    e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_TO_GRAVE)
    e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
    e1:SetCost(s.spcost)
    e1:SetTarget(s.sptg)
    e1:SetOperation(s.spop)
    c:RegisterEffect(e1)
end

function s.proc(c,handler)
    local e1=Effect.CreateEffect(handler)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetCode(EFFECT_SUMMON_PROC)
    e1:SetCondition(s.ntcon)
    e1:SetReset(RESETS_STANDARD_PHASE_END)
    c:RegisterEffect(e1)
    return e1
end
function s.spcfilter(c,handler)
    if not (c:IsLevel(7) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsSummonableCard() and not c:IsPublic()) then return false end
    local pe=s.proc(c,handler)
    local b=c:IsSummonable(true,pe)
    pe:Reset()
    return b
end
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.spcfilter,tp,LOCATION_HAND,0,1,nil,e:GetHandler()) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)
    local tc=Duel.SelectMatchingCard(tp,s.spcfilter,tp,LOCATION_HAND,0,1,1,nil,e:GetHandler()):GetFirst()
    Duel.ConfirmCards(1-tp,tc)
    e:SetLabelObject(tc)
    tc:CreateEffectRelation(e)
    Duel.ShuffleHand(tp)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetOperationInfo(0,CATEGORY_SUMMON,e:GetLabelObject(),1,tp,LOCATION_HAND)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local tc=e:GetLabelObject()
    if not tc or not tc:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_HAND) or not tc:IsControler(tp) then return end
    local pe=s.proc(tc,e:GetHandler())
    if not tc:IsSummonable(true,pe) then pe:Reset() return end
    local e2=Effect.CreateEffect(e:GetHandler())
    e2:SetDescription(3302)
    e2:SetProperty(EFFECT_FLAG_CLIENT_HINT)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_CANNOT_TRIGGER)
    e2:SetReset(RESET_EVENT|(RESETS_STANDARD&~RESET_TOFIELD)|RESET_PHASE|PHASE_END)
    tc:RegisterEffect(e2)
    Duel.Summon(tp,tc,true,pe)
end
function s.ntcon(e,c,minc)
    return c==nil or (minc==0 and c:IsLevel(7) and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0)
end

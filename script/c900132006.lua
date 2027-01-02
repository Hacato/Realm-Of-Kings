-- YuYuYu - The Jukai World
-- scripted by AsahiRei; compatibility correction by Maren Vale
local s,id=GetID()
local SET=0x902
s.listed_series={SET}
function s.initial_effect(c)
    local e=Effect.CreateEffect(c)
    e:SetCategory(CATEGORY_TOHAND)
    e:SetType(EFFECT_TYPE_ACTIVATE)
    e:SetCode(EVENT_FREE_CHAIN)
    e:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    e:SetTarget(s.target)
    e:SetOperation(s.activate)
    c:RegisterEffect(e)
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_FIELD)
    e2:SetCode(EFFECT_UPDATE_ATTACK)
    e2:SetRange(LOCATION_FZONE)
    e2:SetTargetRange(LOCATION_MZONE,0)
    e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,SET))
    e2:SetValue(300)
    c:RegisterEffect(e2)
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_FZONE)
    e3:SetCountLimit(1,{id,1})
    e3:SetCost(s.copycost)
    e3:SetTarget(s.copytg)
    e3:SetOperation(s.copyop)
    c:RegisterEffect(e3)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_EXTRA)
end
function s.thfilter(c)
    return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsSetCard(SET) and c:IsAbleToHand()
end
function s.activate(e,tp)
    if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_EXTRA,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
        local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_EXTRA,0,1,1,nil)
        if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT); Duel.ConfirmCards(1-tp,g) end
    end
end
function s.copyfilter(c)
    return c:IsType(TYPE_SPELL) and c:IsSetCard(SET) and not c:IsCode(id)
        and c:IsAbleToGraveAsCost() and c:CheckActivateEffect(false,false,false)~=nil
end
function s.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.copyfilter,tp,LOCATION_DECK,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
    local tc=Duel.SelectMatchingCard(tp,s.copyfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
    local te=tc and tc:CheckActivateEffect(false,false,false)
    if not te or Duel.SendtoGrave(tc,REASON_COST)==0 then e:SetLabelObject(nil);return end
    e:SetLabel(tc:GetCode())
    e:SetLabelObject(te)
    local cost=te:GetCost()
    if cost then cost(te,tp,eg,ep,ev,re,r,rp,1) end
end
function s.copytg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return true end
    local te=e:GetLabelObject()
    if not te then return end
    local tg=te:GetTarget()
    if tg then tg(te,tp,eg,ep,ev,re,r,rp,1) end
end
function s.copyop(e,tp,eg,ep,ev,re,r,rp)
    if not e:GetHandler():IsRelateToEffect(e) then return end
    local te=e:GetLabelObject()
    if te then local op=te:GetOperation(); if op then op(te,tp,eg,ep,ev,re,r,rp) end end
end

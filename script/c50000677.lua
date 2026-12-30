--Dark Aura - Yell
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e1:SetRange(LOCATION_SZONE)
 e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
 e1:SetTarget(s.protfilter)
 e1:SetValue(aux.tgoval)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e2:SetValue(1)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_TODECK|CATEGORY_DRAW)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_SZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCondition(function(e,tp) return Duel.IsMainPhase(tp) end)
 e3:SetCountLimit(1,id)
 e3:SetCost(Cost.SelfToGrave)
 e3:SetTarget(s.tg)
 e3:SetOperation(s.op)
 c:RegisterEffect(e3)
end
s.listed_names={50000668,50000669}
function s.protfilter(e,c)
 return c:IsFaceup() and c:IsCode(50000668,50000669)
end
function s.filter(c)
 return c:IsAttribute(ATTRIBUTE_DARK) and c:IsType(TYPE_LINK) and c:IsAbleToExtra()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.filter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE,0,2,nil) and Duel.IsPlayerCanDraw(tp,1) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE,0,2,99,nil)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetTargetCards(e)
 if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then
  Duel.BreakEffect()
  Duel.Draw(tp,1,REASON_EFFECT)
 end
end

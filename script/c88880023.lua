--Cogs that Change CREATION
local s,id=GetID()
local SET=0x8df
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_REMOVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.drtg)
 e2:SetOperation(s.drop)
 c:RegisterEffect(e2)
end
function s.thfilter(c,sc)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and c:GetScale()<=sc and c:IsAbleToHand()
  and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.costfilter(c,tp)
 return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsDestructable()
  and (Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK|LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil,c:GetScale()) or s.thfilter(c,c:GetScale()))
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_ONFIELD,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local tc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp):GetFirst()
 e:SetLabel(tc:GetScale())
 Duel.Destroy(tc,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK|LOCATION_GRAVE|LOCATION_EXTRA)
end
function s.op(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK|LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil,e:GetLabel())
 if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
end
function s.matfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM)
end
function s.xyzfilter(c)
 return c:IsType(TYPE_XYZ) and (c:IsSetCard(SET) or c:GetOverlayGroup():IsExists(s.matfilter,1,nil))
end
function s.tdfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp)
 local c=e:GetHandler()
 local dc=Duel.Draw(tp,1,REASON_EFFECT)
 if dc==0 or not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 local ct=Duel.GetMatchingGroupCount(s.xyzfilter,tp,LOCATION_MZONE,0,nil)
 if ct>0 and Duel.IsPlayerCanDraw(tp,ct) and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then dc=dc+Duel.Draw(tp,ct,REASON_EFFECT) end
 local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,nil)
 local n=math.min(dc,#g)
 if n>0 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(g:Select(tp,n,n,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end

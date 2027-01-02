--Wave that Erases CREATION
local s,id=GetID()
local SET=0x8df
function s.initial_effect(c)
 local ea=aux.AddEquipProcedure(c,0,function(tc) return tc:IsSetCard(SET) and tc:IsType(TYPE_XYZ) end)
 ea:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_EQUIP)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(1000)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCode(EVENT_BATTLE_DESTROYING)
 e2:SetCountLimit(1,{id,2})
 e2:SetCondition(s.descon)
 e2:SetTarget(s.destg)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_REMOVE)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
 e3:SetCode(EVENT_REMOVE)
 e3:SetCountLimit(1,{id,1})
 e3:SetTarget(s.tg)
 e3:SetOperation(s.op)
 c:RegisterEffect(e3)

end
function s.descon(e,tp,eg)
 local tc=e:GetHandler():GetEquipTarget()
 return tc and eg:IsContains(tc) and tc:GetBattleTarget() and tc:GetBattleTarget():IsControler(1-tp)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.desop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
 local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,0,LOCATION_ONFIELD,1,1,nil)
 Duel.Destroy(g,REASON_EFFECT)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_ONFIELD|LOCATION_HAND) and chkc:IsAbleToRemove() end
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 if Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
  Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
 end
 local hg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_HAND,nil)
 if #hg>0 then Duel.SetTargetCard(hg:RandomSelect(tp,1)) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.tdfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.op(e,tp)
 local c=e:GetHandler()
 if Duel.Draw(tp,1,REASON_EFFECT)==0 or not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 local g=Duel.GetTargetCards(e)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then Duel.Remove(g,POS_FACEUP,REASON_EFFECT) end
 if Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end

--Workshop the Defines CREATION
local s,id=GetID()
local SET=0x8df
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 e1:SetCondition(s.con)
 e1:SetCost(s.cost)
 e1:SetTarget(s.tg)
 e1:SetOperation(s.op)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
 e2:SetCode(EVENT_REMOVE)
 e2:SetCountLimit(1,{id,1})
 e2:SetTarget(s.drtg)
 e2:SetOperation(s.drop)
 c:RegisterEffect(e2)
end
function s.matfilter(c)
 return c:IsSetCard(SET) and c:IsType(TYPE_PENDULUM)
end
function s.xyzmat(c)
 return c:IsType(TYPE_XYZ) and c:GetOverlayGroup():IsExists(s.matfilter,1,nil)
end
function s.con(e,tp)
 return (Duel.GetFieldGroupCount(tp,LOCATION_MZONE|LOCATION_PZONE,0)==0)
  or Duel.IsExistingMatchingCard(s.xyzmat,tp,LOCATION_MZONE,0,1,nil)
end
function s.exfilter(c,e,tp,sc)
 return c:IsSetCard(SET) and c:IsType(TYPE_XYZ) and c:IsRank(sc) and c:IsFacedown()
  and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0 and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_XYZ,tp,false,false)
end
function s.pair(g,e,tp)
 return #g==2 and g:GetFirst():GetScale()==g:GetNext():GetScale() and Duel.IsExistingMatchingCard(s.exfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,g:GetFirst():GetScale())
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.matfilter,tp,LOCATION_HAND,0,nil)
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,2,2,s.pair,1,tp,HINTMSG_XMATERIAL,s.pair)
 Duel.ConfirmCards(1-tp,sg)
 sg:KeepAlive()
 e:SetLabelObject(sg)
 Duel.ShuffleHand(tp)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.op(e,tp)
 local g=e:GetLabelObject()
 if not g then return end
 local mg=g:Filter(function(c) return c:IsLocation(LOCATION_HAND) and c:IsControler(tp) end,nil)
 g:DeleteGroup()
 if not s.pair(mg,e,tp) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.exfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,mg:GetFirst():GetScale()):GetFirst()
 if not tc then return end
 tc:SetMaterial(mg)
 Duel.Overlay(tc,mg)
 if Duel.SpecialSummon(tc,SUMMON_TYPE_XYZ,tp,tp,false,false,POS_FACEUP)==0 then return end
 tc:CompleteProcedure()
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
 e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e1:SetTargetRange(1,0)
 e1:SetTarget(function(e,c) return not c:IsType(TYPE_XYZ|TYPE_PENDULUM) end)
 e1:SetReset(RESET_PHASE|PHASE_END)
 Duel.RegisterEffect(e1,tp)
end
function s.tdfilter(c)
 return s.matfilter(c) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsAbleToDeck()
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() and chkc:IsType(TYPE_XYZ) end
 if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
 local g=Duel.GetMatchingGroup(function(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) end,tp,LOCATION_MZONE,0,nil)
 local n=Duel.IsExistingMatchingCard(s.xyzmat,tp,LOCATION_MZONE,0,1,nil) and math.min(2,#g) or math.min(1,#g)
 if n>0 then Duel.SelectTarget(tp,function(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) end,tp,LOCATION_MZONE,0,n,n,nil) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp)
 local c=e:GetHandler()
 if Duel.Draw(tp,1,REASON_EFFECT)==0 or not c:IsRelateToEffect(e) or Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==0 then return end
 local g=Duel.GetTargetCards(e):Filter(function(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) end,nil)
 for tc in aux.Next(g) do
  local mg=Duel.GetFieldGroup(tp,LOCATION_GRAVE,0)
  if #mg>0 then
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
   Duel.Overlay(tc,mg:Select(tp,1,1,nil),true)
  end
 end
 if Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,nil) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
  Duel.SendtoDeck(Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_GRAVE|LOCATION_EXTRA,0,1,1,nil),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 end
end

--Tearlaments Rhine
local s,id=GetID()
local CANON=800000581
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,false,true,s.matfilter,s.matfilter,s.matfilter)
 local e0=Effect.CreateEffect(c)
 e0:SetType(EFFECT_TYPE_SINGLE)
 e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e0:SetCode(EFFECT_MATERIAL_CHECK)
 e0:SetValue(s.matcheck)
 c:RegisterEffect(e0)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH|CATEGORY_TOGRAVE|CATEGORY_TODECK)
 e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY)
 e1:SetCode(EVENT_SPSUMMON_SUCCESS)
 e1:SetLabelObject(e0)
 e1:SetCondition(function(e) return e:GetHandler():IsFusionSummoned() and e:GetLabelObject():GetLabel()>0 end)
 e1:SetTarget(s.opttg)
 e1:SetOperation(s.optop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,4))
 e2:SetCategory(CATEGORY_DISABLE)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_TO_GRAVE)
 e2:SetCondition(function(e) local c=e:GetHandler() return c:IsFusionSummoned() and c:IsReason(REASON_EFFECT) end)
 e2:SetTarget(s.negtg)
 e2:SetOperation(s.negop)
 c:RegisterEffect(e2)
end
s.listed_series={SET_TEARLAMENTS}
function s.same(c,code,fc,st,tp) return c:GetCode(fc,st,tp)==code end
function s.matfilter(c,fc,st,tp,sub,mg,sg)
 return c:IsRace(RACE_AQUA,fc,st,tp) and (not sg or not sg:IsExists(s.same,1,c,c:GetCode(fc,st,tp),fc,st,tp))
end
function s.matcheck(e,c)
 local g=c:GetMaterial()
 e:SetLabel(g and g:FilterCount(Card.IsSetCard,nil,SET_TEARLAMENTS) or 0)
end
function s.thfilter(c) return c:IsSetCard(SET_TEARLAMENTS) and c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToHand() end
function s.bottomfilter(c) return c:IsAbleToDeck() end
function s.available(tp)
 return Duel.GetFlagEffect(tp,CANON)==0 and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil),
  Duel.GetFlagEffect(tp,CANON+1000000)==0 and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 and Duel.GetDeckbottomGroup(tp,1):GetFirst():IsAbleToGrave(),
  Duel.GetFlagEffect(tp,CANON+2000000)==0 and Duel.IsExistingMatchingCard(s.bottomfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
function s.opttg(e,tp,eg,ep,ev,re,r,rp,chk)
 local b1,b2,b3=s.available(tp)
 if chk==0 then return b1 or b2 or b3 end
 e:SetLabel(e:GetLabelObject():GetLabel())
end
function s.optop(e,tp)
 for i=1,e:GetLabel() do
  local b1,b2,b3=s.available(tp)
  if not (b1 or b2 or b3) then break end
  if i>1 and not Duel.SelectYesNo(tp,aux.Stringid(id,5)) then break end
  local op=Duel.SelectEffect(tp,{b1,aux.Stringid(id,1)},{b2,aux.Stringid(id,2)},{b3,aux.Stringid(id,3)})
  if op==1 then
   Duel.RegisterFlagEffect(tp,CANON,RESET_PHASE|PHASE_END,0,1)
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
   local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
   if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then Duel.ConfirmCards(1-tp,g) end
  elseif op==2 then
   Duel.RegisterFlagEffect(tp,CANON+1000000,RESET_PHASE|PHASE_END,0,1)
   Duel.SendtoGrave(Duel.GetDeckbottomGroup(tp,1),REASON_EFFECT)
  elseif op==3 then
   Duel.RegisterFlagEffect(tp,CANON+2000000,RESET_PHASE|PHASE_END,0,1)
   Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
   local g=Duel.SelectMatchingCard(tp,s.bottomfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
   if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT) end
  else break end
 end
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,#g,0,0)
end
function s.negop(e,tp)
 for tc in Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil):Iter() do
  tc:NegateEffects(e:GetHandler(),nil,true)
 end
end

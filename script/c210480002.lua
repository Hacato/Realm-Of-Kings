--D - Field
local s,id=GetID()
local CLOCK,DARK_CITY,DREADMASTER=75041269,53527835,40591390
local CLOCK_COUNTER=0x1b
function s.initial_effect(c)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetOperation(s.activate)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e2:SetCode(EVENT_CHAINING)
 e2:SetRange(LOCATION_SZONE)
 e2:SetCondition(s.ctcon)
 e2:SetOperation(s.ctop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,2))
 e3:SetCategory(CATEGORY_TODECK|CATEGORY_DESTROY|CATEGORY_ATKCHANGE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_SZONE)
 e3:SetTarget(s.tdtg)
 e3:SetOperation(s.tdop)
 c:RegisterEffect(e3)
end
s.counter_place_list={CLOCK_COUNTER}
s.listed_series={SET_DESTINY_HERO}
s.listed_names={CLOCK,DARK_CITY,DREADMASTER}
function s.filter(c,tp)
 return c:IsCode(CLOCK,DARK_CITY) and c:GetActivateEffect() and c:GetActivateEffect():IsActivatable(tp,true,true)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil,tp)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
  local tc=g:Select(tp,1,1,nil):GetFirst()
  Duel.ActivateFieldSpell(tc,e,tp,eg,ep,ev,re,r,rp)
 end
end
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
 return re:IsMonsterEffect() and re:GetHandler():IsSetCard(SET_DESTINY_HERO)
end
function s.clockfilter(c) return c:IsFaceup() and c:IsCode(CLOCK) and c:IsCanAddCounter(CLOCK_COUNTER,1) end
function s.ctop(e,tp)
 local g=Duel.GetMatchingGroup(s.clockfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
 for tc in g:Iter() do tc:AddCounter(CLOCK_COUNTER,1) end
end
function s.tdfilter(c)
 return c:IsMonster() and c:IsSetCard(SET_DESTINY_HERO) and c:IsAbleToDeck()
  and (c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_REMOVED) and c:IsFaceup()))
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and s.tdfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectTarget(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,tp,0)
 Duel.SetPossibleOperationInfo(0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
end
function s.dfilter(c) return c:IsType(TYPE_SPELL|TYPE_TRAP) end
function s.tdop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not aux.NecroValleyFilter(aux.TRUE)(tc)
  or Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)==0
  or not tc:IsLocation(LOCATION_DECK|LOCATION_EXTRA) then return end
 local dread=tc:IsCode(DREADMASTER) and tc:IsLocation(LOCATION_DECK) and tc:IsControler(tp)
 local g=Duel.GetMatchingGroup(s.dfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
 if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local sg=g:Select(tp,1,1,nil)
  if #sg>0 then Duel.HintSelection(sg) Duel.Destroy(sg,REASON_EFFECT) end
 end
 if dread then
  local dg=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsSetCard,SET_DESTINY_HERO),tp,LOCATION_MZONE,0,nil)
  for sc in dg:Iter() do sc:UpdateAttack(1000,RESET_EVENT|RESETS_STANDARD,e:GetHandler()) end
 end
end

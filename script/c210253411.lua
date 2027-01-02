-- Radiance with Eyes of Blue
local s, id = GetID()
function s.initial_effect(c)
  --Activate
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_ACTIVATE)
  e1:SetCode(EVENT_FREE_CHAIN)
  c:RegisterEffect(e1)
  --Draw
  local e1 = Effect.CreateEffect(c)
  e1:SetCategory(CATEGORY_DRAW)
  e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
  e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
  e1:SetCode(EVENT_TO_GRAVE)
  e1:SetCondition(s.drawcon)
  e1:SetTarget(s.drawtg)
  e1:SetOperation(s.drawop)
  c:RegisterEffect(e1)
  --Search
  local e2 = Effect.CreateEffect(c)
  e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_DESTROY)
  e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
  e2:SetCode(EVENT_SUMMON_SUCCESS)
  e2:SetProperty(EFFECT_FLAG_DELAY)
  e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.condition)
  e2:SetTarget(s.target)
  e2:SetOperation(s.operation)
  c:RegisterEffect(e2)
  local e3 = e2:Clone()
  e3:SetCode(EVENT_SPSUMMON_SUCCESS)
  c:RegisterEffect(e3)
end
s.listed_names={CARD_BLUEEYES_W_DRAGON}
s.listed_series={0xdd}

-- Draw Effect on Destruction
function s.drawcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT)
    and rp==1-tp and c:IsPreviousControler(tp)
end
function s.bewdfilter(c)
	return c:IsCode(CARD_BLUEEYES_W_DRAGON) and (c:IsFaceup() or not c:IsOnField())
end
function s.drawtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local ct=Duel.GetMatchingGroupCount(s.bewdfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
 if chk==0 then return ct>0 and Duel.IsPlayerCanDraw(tp,ct) end
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end
function s.drawop(e,tp,eg,ep,ev,re,r,rp)
 local ct=Duel.GetMatchingGroupCount(s.bewdfilter,tp,LOCATION_MZONE|LOCATION_GRAVE,0,nil)
 if ct>0 then Duel.Draw(tp,ct,REASON_EFFECT) end
end
-- Special Summon Blue-Eyes or add Light Tuner

-- Check for Summon of a Blue-Eyes monster.
function s.condition(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(aux.FaceupFilter(Card.IsSetCard,SET_BLUE_EYES),1,nil)
end
-- Filter for adding Light Tuner
function s.addfilter(c)
  return c:IsLevel(1) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsType(TYPE_TUNER) and c:IsAbleToHand()
end
function s.setfilter(c,ignore)
	return (c:ListsCode(CARD_BLUEEYES_W_DRAGON) or c:ListsCode(23995346)) 
  and c:IsType(TYPE_SPELL+TYPE_TRAP) and not c:IsCode(id) and c:IsSSetable(ignore)
end
-- Per-player choice lock remains even if this card leaves the field.
function s.used(tp,index)
 return Duel.GetFlagEffect(tp,id+index*100000000)>0
end
function s.lock(tp,index)
 Duel.RegisterFlagEffect(tp,id+index*100000000,RESET_PHASE|PHASE_END,0,1)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local badd=not s.used(tp,1) and Duel.IsExistingMatchingCard(s.addfilter,tp,LOCATION_DECK,0,1,nil)
 local bset=not s.used(tp,2) and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil,false)
 local bdes=not s.used(tp,3) and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil)
 if chk==0 then return badd or bset or bdes end
 local op=Duel.SelectEffect(tp,{badd,aux.Stringid(id,0)},{bset,aux.Stringid(id,1)},{bdes,aux.Stringid(id,2)})
 e:SetLabel(op)
 if op==1 then Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK) end
 if op==3 then Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD) end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local op=e:GetLabel()
 if s.used(tp,op) then return end
 if op==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.addfilter,tp,LOCATION_DECK,0,1,1,nil)
  if #g>0 then
   s.lock(tp,op)
   Duel.SendtoHand(g,nil,REASON_EFFECT)
   Duel.ConfirmCards(1-tp,g)
  end
 elseif op==2 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
  local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil,false)
  if #g>0 then s.lock(tp,op) Duel.SSet(tp,g:GetFirst()) end
 elseif op==3 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
  if #g>0 then s.lock(tp,op) Duel.Destroy(g,REASON_EFFECT) end
 end
end

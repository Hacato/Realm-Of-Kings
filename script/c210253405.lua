-- Blue-Eyes Krystal Dragon
local s,id=GetID()
function s.initial_effect(c)
  -- Special self from hand by bouncing Effect Monster.
  local e1=Effect.CreateEffect(c)
  e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
  e1:SetType(EFFECT_TYPE_QUICK_O)
  e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
  e1:SetCode(EVENT_FREE_CHAIN)
  e1:SetRange(LOCATION_HAND)
  e1:SetCountLimit(1,id)
  e1:SetCost(s.spcost)
  e1:SetTarget(s.sptg)
  e1:SetOperation(s.spop)
  c:RegisterEffect(e1)
  -- on battle destroy, draw 2 or special Blue-Eyes
  local e2=Effect.CreateEffect(c)
  e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
  e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
  --e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
  e2:SetCode(EVENT_BATTLE_DESTROYING)
  e2:SetCondition(aux.bdocon)
 e2:SetTarget(s.target)
  e2:SetOperation(s.operation)
  c:RegisterEffect(e2)
end
s.listed_names = {CARD_BLUEEYES_W_DRAGON}

-- Special Summon self from hand and bounce the target.
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return not e:GetHandler():IsPublic() end
 Duel.ConfirmCards(1-tp,e:GetHandler())
end
function s.spfilter(c)
	return c:IsType(TYPE_EFFECT) and c:IsFaceup() and c:IsAbleToHand() and not c:IsCode(id)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.spfilter(chkc) end
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_MZONE,0,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
		end
	end
end

-- Filter Level 1 LIGHT Tuner
function s.discfilter(c)
  return c:IsLevel(1) and c:IsType(TYPE_TUNER) and c:IsAttribute(ATTRIBUTE_LIGHT)
    and c:IsDiscardable()
end
-- Filter "Blue-Eyes White Dragon"
function s.bewdfilter(c,e,tp)
  return c:IsCode(CARD_BLUEEYES_W_DRAGON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- On Battle Destroy, choose 1.
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local bs=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.bewdfilter,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp)
 local bd=Duel.IsPlayerCanDraw(tp,2)
 if chk==0 then return bs or bd end
 local op=Duel.SelectEffect(tp,{bd,aux.Stringid(id,0)},{bs,aux.Stringid(id,1)})
 e:SetLabel(op)
 if op==1 then
  Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
  Duel.SetOperationInfo(0,CATEGORY_HANDES,nil,0,tp,1)
 else
  Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
 end
end
-- draw cards or special summon
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 if e:GetLabel()==1 then
  if Duel.Draw(tp,2,REASON_EFFECT)==2 then
   Duel.ShuffleHand(tp)
   Duel.BreakEffect()
   Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT|REASON_DISCARD)
  end
 else
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.bewdfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp)
  if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
 end
end

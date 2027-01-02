--Genex Ally Hexagram
local s,id=GetID()
function s.initial_effect(c)
	--Synchro Summon
	c:EnableReviveLimit()
	Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
	--Attribute change
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_ATTRIBUTE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.attval)
	c:RegisterEffect(e1)
	--Unaffected by activated effect
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,SET_GENEX))
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetValue(s.unaval)
	c:RegisterEffect(e2)
	--ATK up
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,SET_GENEX))
	e3:SetTargetRange(LOCATION_MZONE,0)
	e3:SetValue(s.atkval)
	c:RegisterEffect(e3)
	--Attribute chnage 2
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id)
	e4:SetCost(s.atchcost)
	e4:SetTarget(s.atchtg)
	e4:SetOperation(s.atchop)
	c:RegisterEffect(e4)
end
s.listed_series={SET_GENEX}
--Attribute change
function s.attfilter(c)
    return c:IsSetCard(SET_GENEX) and c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.attval(e,c)
	local att=0
	local g=Duel.GetMatchingGroup(s.attfilter,e:GetHandlerPlayer(),LOCATION_MZONE+LOCATION_GRAVE,0,e:GetHandler())
	for tc in aux.Next(g) do
		att=att|tc:GetAttribute()
	end
	return att
end
--Unaffected by activated effects
function s.unaval(e,te)
 local tc=te:GetHandler()
 if not tc or te:GetHandlerPlayer()==e:GetHandlerPlayer() or not te:IsActiveType(TYPE_MONSTER) or not te:IsActivated() then return false end
 local att=0
 for gc in aux.Next(Duel.GetMatchingGroup(s.attfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,nil)) do att=att|gc:GetAttribute() end
 return (tc:GetAttribute()&att)~=0
end
--ATK up
function s.atkval(e,c)
 local mask=s.fieldgyattr(e:GetHandlerPlayer())
 local n=0
 while mask~=0 do n=n+1 mask=mask&(mask-1) end
 return n*300
end
function s.visiblemonster(c)
 return c:IsMonster() and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup())
end
function s.fieldgyattr(tp)
 local mask=0
 for tc in aux.Next(Duel.GetMatchingGroup(s.visiblemonster,tp,LOCATION_MZONE|LOCATION_GRAVE,LOCATION_MZONE|LOCATION_GRAVE,nil)) do mask=mask|tc:GetAttribute() end
 return mask
end
--Attribute chnage 2
function s.spfilter(c,e,tp,att)
	return c:IsMonster() and c:IsSetCard(SET_GENEX) and c:IsAttribute(att) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.atchcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
function s.atchtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc~=c and chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,c)
 Duel.SetPossibleOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE)
end
function s.atchop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsFaceup() or not tc:IsRelateToEffect(e) or tc:IsImmuneToEffect(e) then return end
 local snapshot=s.fieldgyattr(tp)
 if snapshot==0 then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_ADD_ATTRIBUTE)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetValue(snapshot)
 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
 tc:RegisterEffect(e1)
 local att=0
 for gc in aux.Next(Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsMonster),tp,LOCATION_MZONE,0,nil)) do att=att|gc:GetAttribute() end
 local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND|LOCATION_DECK|LOCATION_GRAVE,0,nil,e,tp,att)
 if att~=0 and #g>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local sg=g:Select(tp,1,1,nil)
  Duel.BreakEffect()
  Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
 end
end

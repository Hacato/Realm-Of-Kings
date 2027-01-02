--Super Vehicroid Supercharged Transporter
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	Fusion.AddProcMix(c,true,true,211040057,984114) 
	--Alt Special Summon (Fusion Summon by sending)
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SPSUMMON_PROC)
	e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetCondition(s.altcon)
	e0:SetOperation(s.altop)
	c:RegisterEffect(e0)
	--On Fusion Summon: Special Summon 2 "Roid"
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
    e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	--If Roid card(s) added to hand, you can Set them
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetRange(LOCATION_MZONE)
    e2:SetProperty(EFFECT_FLAG_DELAY)
    e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.setcon)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end

function s.altfilter(c)
	return c:IsCode(97705809,211040064) and c:IsLocation(LOCATION_SZONE) and c:IsType(TYPE_TRAP) and c:IsFacedown() and c:IsAbleToGraveAsCost()
end
function s.matfilter(c)
	return c:IsCode(211040057,984114) and c:IsAbleToGraveAsCost()
end
function s.altcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.IsExistingMatchingCard(s.altfilter,tp,LOCATION_ONFIELD,0,1,nil)
		and Duel.IsExistingMatchingCard(s.matfilter,tp,LOCATION_MZONE,0,1,nil)
		and Duel.IsExistingMatchingCard(function(tc) return s.matfilter(tc) and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0 end,tp,LOCATION_MZONE,0,1,nil)
end
function s.altop(e,tp,eg,ep,ev,re,r,rp,c)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g1=Duel.SelectMatchingCard(tp,s.altfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g2=Duel.SelectMatchingCard(tp,function(tc) return s.matfilter(tc) and Duel.GetLocationCountFromEx(tp,tp,tc,c)>0 end,tp,LOCATION_MZONE,0,1,1,nil)
	g1:Merge(g2)
	Duel.ConfirmCards(1-tp,g1:Filter(Card.IsFacedown,nil))
 Duel.SendtoGrave(g1,REASON_COST|REASON_MATERIAL)
end

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.spfilter(c,e,tp)
	return (not c:IsLocation(LOCATION_REMOVED) or c:IsFaceup()) and c:IsSetCard(0x16) and c:IsMonster() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT)
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then return end
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,2,nil,e,tp)
	if #g==2 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

s.listed_names={97705809,211040064}
s.listed_series={SET_ROID}
s.material_setcode=SET_ROID
function s.cfilter(c,tp)
 return c:IsSetCard(SET_ROID) and c:IsControler(tp) and c:IsLocation(LOCATION_HAND)
end
function s.settable(c,tp,e)
 if c:IsMonster() then
  return not c:IsType(TYPE_RITUAL|TYPE_SPSUMMON) and not Duel.IsPlayerAffectedByEffect(tp,EFFECT_CANNOT_MSET)
   and not c:IsHasEffect(EFFECT_CANNOT_MSET)
 end
 return c:IsSpellTrap() and c:IsSSetable()
end
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
 return eg:IsExists(function(c) return s.cfilter(c,tp) and s.settable(c,tp,e) end,1,nil)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
 local g=eg:Filter(s.cfilter,nil,tp)
 local mg=Group.CreateGroup()
 for tc in aux.Next(g) do
  if s.settable(tc,tp,e) then
   if tc:IsMonster() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
    if Duel.MoveToField(tc,tp,tp,LOCATION_MZONE,POS_FACEDOWN_DEFENSE,true) then tc:SetStatus(STATUS_SET_TURN|STATUS_FORM_CHANGED,true)
     mg:AddCard(tc) end
   elseif tc:IsSpellTrap() and (tc:IsFieldSpell() or Duel.GetLocationCount(tp,LOCATION_SZONE)>0) then
    Duel.SSet(tp,tc)
   end
  end
 end
 if #mg>0 then
  Duel.ConfirmCards(1-tp,mg)
  Duel.RaiseEvent(mg,EVENT_MSET,e,REASON_EFFECT,tp,tp,0)
 end
end
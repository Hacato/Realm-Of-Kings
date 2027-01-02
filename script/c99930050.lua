--OTNN Attribute Boost
--Scripted by Hacato
local s,id=GetID()

function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end

--Target OTNN Xyz
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x993) and c:IsType(TYPE_XYZ)
end

function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.filter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end

--Warrior to attach
function s.matfilter(c,e,tp,tc)
	return c:IsRace(RACE_WARRIOR)
		and c:IsCanBeXyzMaterial(tc,tp,REASON_EFFECT)
end

function s.activate(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or tc:IsImmuneToEffect(e) then return end
 local ee=Effect.CreateEffect(e:GetHandler())
 ee:SetType(EFFECT_TYPE_SINGLE)
 ee:SetCode(EFFECT_UPDATE_RANK)
 ee:SetValue(tc:GetRank())
 ee:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(ee)
 if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.matfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,nil,e,tp,tc) then return end
 Duel.BreakEffect()
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
 local ac=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.matfilter),tp,LOCATION_DECK|LOCATION_GRAVE,0,1,1,nil,e,tp,tc):GetFirst()
 if not ac then return end
 local atk=math.max(0,ac:GetAttack())
 Duel.Overlay(tc,ac,true)
 if ac:GetOverlayTarget()==tc then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE);e1:SetCode(EFFECT_UPDATE_ATTACK);e1:SetValue(math.floor(atk/2))
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END);tc:RegisterEffect(e1)
 end
end

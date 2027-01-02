--Gun Cannon Fusion
local s,id=GetID()
Duel.LoadScript("dark-machine-coin.lua")
function s.initial_effect(c)
	--Activate
	local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_ACTIVATE)
 e1:SetCode(EVENT_FREE_CHAIN)
 e1:SetTarget(s.fusiontg)
 e1:SetOperation(s.fusionop)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_DESTROY)
	e1:SetCountLimit(1,id)
	c:RegisterEffect(e1)
	--Add itself from the GY
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_COIN+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
end
s.toss_coin=true
s.listed_names={3113667}
function s.ffilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_MACHINE)
end
function s.matfil(c,e)
 return c:IsDestructable(e) and not c:IsImmuneToEffect(e) and c:IsCanBeFusionMaterial(nil,SUMMON_TYPE_FUSION|MATERIAL_FUSION)
end
function s.fcheck(tp,sg,fc)
 return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)
end
function s.exfilter(c,e)
 return c:IsMonster() and c.toss_coin and s.matfil(c,e)
end
function s.materials(e,tp)
 local mg=Duel.GetMatchingGroup(s.matfil,tp,LOCATION_HAND|LOCATION_MZONE,0,nil,e)
 local ext=Group.CreateGroup()
 if Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 then
  ext=Duel.GetMatchingGroup(s.exfilter,tp,LOCATION_DECK,0,nil,e)
 end
 return mg+ext,ext
end
function s.fuscheck(c,e,tp,mg)
 return c:IsType(TYPE_FUSION) and s.ffilter(c) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION|MATERIAL_FUSION,tp,false,false)
  and c:CheckFusionMaterial(mg,nil,tp)
end
function s.fusiontg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then
  local mg,ext=s.materials(e,tp)
  Fusion.ExtraGroup=ext
  Fusion.CheckAdditional=s.fcheck
  local ok=Duel.IsExistingMatchingCard(s.fuscheck,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg)
  Fusion.ExtraGroup=nil
  Fusion.CheckAdditional=nil
  return ok
 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,tp,LOCATION_HAND|LOCATION_MZONE|LOCATION_DECK)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
function s.fusionop(e,tp)
 local mg,ext=s.materials(e,tp)
 Fusion.ExtraGroup=ext
 Fusion.CheckAdditional=s.fcheck
 local g=Duel.GetMatchingGroup(s.fuscheck,tp,LOCATION_EXTRA,0,nil,e,tp,mg)
 if #g==0 then Fusion.ExtraGroup=nil Fusion.CheckAdditional=nil return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=g:Select(tp,1,1,nil):GetFirst()
 local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,tp)
 Fusion.ExtraGroup=nil
 Fusion.CheckAdditional=nil
 if #mat==0 then return end
 tc:SetMaterial(mat)
 Duel.Destroy(mat,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
 local operated=Duel.GetOperatedGroup()
 if not operated:Includes(mat) or mat:FilterCount(Card.IsReason,nil,REASON_DESTROY)~=#mat then return end
 Duel.BreakEffect()
 if Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)>0 then
  tc:CompleteProcedure()
  s.stage2(e,tc,tp,mat,3)
 end
end
function s.stage2(e,tc,tp,sg,chk)
    local c=e:GetHandler()
	if chk==3 and tc and tc:IsLocation(LOCATION_MZONE) then
		--Cannot be negated
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(3308)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT|EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_FIELD)
  e1:SetRange(LOCATION_MZONE)
  e1:SetCode(EFFECT_CANNOT_INACTIVATE)
  e1:SetValue(s.efilter)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1,true)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_CANNOT_DISEFFECT)
        e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetRange(LOCATION_MZONE)
		e2:SetValue(s.efilter)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2,true)
        --Cannot special summon
        local e3=Effect.CreateEffect(c)
        e3:SetDescription(aux.Stringid(id,0))
        e3:SetType(EFFECT_TYPE_FIELD)
        e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT|EFFECT_FLAG_CANNOT_DISABLE)
        e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
        e3:SetTargetRange(1,0)
        e3:SetTarget(s.splimit)
        e3:SetReset(RESET_PHASE+PHASE_END)
        Duel.RegisterEffect(e3,tp)
 end
end
function s.efilter(e,ct)
	local te=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT)
	return te:GetHandler()==e:GetHandler()
end
function s.splimit(e,c)
	return not (c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_DARK))
end
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	Duel.PayLPCost(tp,1000)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,2)
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local ct=DarkMachine.Heads(DarkMachine.Coin(e,tp,2,true,false))
 if ct>0 then Duel.Damage(1-tp,ct*500,REASON_EFFECT) end
 if ct==2 and c:IsRelateToEffect(e) and aux.NecroValleyFilter(Card.IsAbleToHand)(c) and Duel.SelectYesNo(tp,2200) then
  Duel.BreakEffect()
  Duel.SendtoHand(c,nil,REASON_EFFECT)
 end
end
